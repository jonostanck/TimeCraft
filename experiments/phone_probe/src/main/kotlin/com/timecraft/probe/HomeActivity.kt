package com.timecraft.probe

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.app.AlertDialog
import android.bluetooth.BluetoothManager
import android.content.pm.PackageManager
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.graphics.LinearGradient
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.PixelFormat
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.Drawable
import android.graphics.drawable.BitmapDrawable
import android.net.Uri
import android.os.Bundle
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.window.OnBackInvokedDispatcher
import android.provider.OpenableColumns
import android.text.TextUtils
import android.view.Gravity
import android.view.View
import android.view.WindowInsets
import android.widget.Button
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import java.lang.ref.WeakReference
import kotlin.concurrent.thread

/** Experimental account setup. Band transfer and other preview features remain disabled. */
class HomeActivity : Activity() {
    private val ink = Color.rgb(25, 19, 34)
    private val panel = Color.rgb(64, 54, 80)
    private val edge = Color.rgb(143, 125, 157)
    private val white = Color.rgb(248, 246, 235)
    private val muted = Color.rgb(205, 194, 209)
    private val gold = Color.rgb(243, 200, 105)
    private val green = Color.rgb(135, 205, 86)
    private lateinit var pixel: Typeface
    private var page = "home"
    private var xiaomiBack = "home"
    private var faceName: String? = null
    private var appName: String? = null
    private var currentScroll: ScrollView? = null
    private var backdropView: View? = null
    private var attemptsLabel: TextView? = null
    private val uiHandler = Handler(Looper.getMainLooper())
    private val refreshAttempts = object : Runnable {
        override fun run() {
            attemptsLabel?.text = getString(R.string.xiaomi_attempts_left,
                LoginAttemptStore.available(this@HomeActivity, System.currentTimeMillis()))
            uiHandler.postDelayed(this, 60_000)
        }
    }
    private val iconBitmaps = mutableMapOf<Int, Bitmap>()

    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        pixel = resources.getFont(R.font.jersey20)
        page = state?.getString("page") ?: "home"
        xiaomiBack = state?.getString("xiaomiBack") ?: "home"
        if (XiaomiFlow.attempt == null && !XiaomiFlow.setup.busy() && XiaomiFlow.setup.device() == null) {
            val address = state?.getString("xiaomiSelectedAddress")
            val name = state?.getString("xiaomiSelectedName")
            val region = state?.getString("xiaomiSelectedRegion")
            if (address != null && name != null && region != null) {
                runCatching {
                    XiaomiFlow.region = region
                    XiaomiFlow.regionConfirmed = state.getBoolean("xiaomiRegionConfirmed")
                    XiaomiFlow.setup.select(address, name, region)
                    if (state.getBoolean("xiaomiInterrupted") || state.getBoolean("xiaomiPendingLookup")) {
                        XiaomiFlow.status = getString(R.string.xiaomi_session_lost)
                    } else if (state.getBoolean("xiaomiPendingLogin")) XiaomiFlow.attempt = XiaomiFlow.setup.begin()
                }
            }
        }
        faceName = state?.getString("face")
        appName = state?.getString("app")
        @Suppress("DEPRECATION")
        window.decorView.systemUiVisibility = View.SYSTEM_UI_FLAG_LAYOUT_STABLE or View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
        window.statusBarColor = Color.TRANSPARENT
        window.navigationBarColor = ink
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            onBackInvokedDispatcher.registerOnBackInvokedCallback(OnBackInvokedDispatcher.PRIORITY_DEFAULT) {
                if (page == "home") finish() else back()
            }
        }
        render()
    }

    override fun onResume() {
        super.onResume()
        active = WeakReference(this)
        if (page == "xiaomi") render()
        uiHandler.post(refreshAttempts)
    }

    override fun onPause() {
        uiHandler.removeCallbacks(refreshAttempts)
        super.onPause()
    }

    override fun onDestroy() {
        if (active?.get() === this) active = null
        super.onDestroy()
    }

    companion object {
        private var active: WeakReference<HomeActivity>? = null
        private const val XIAOMI_LOGIN = 120
        private const val BLUETOOTH_PERMISSION = 121
        private fun refreshActive() {
            active?.get()?.let { activity -> activity.runOnUiThread {
                if (!activity.isFinishing && !activity.isDestroyed && activity.page == "xiaomi") activity.render()
            } }
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        outState.putString("page", page)
        outState.putString("xiaomiBack", xiaomiBack)
        synchronized(XiaomiFlow) {
            XiaomiFlow.setup.device()?.let {
                outState.putString("xiaomiSelectedAddress", it.address)
                outState.putString("xiaomiSelectedName", it.name)
                outState.putString("xiaomiSelectedRegion", it.region)
                outState.putBoolean("xiaomiRegionConfirmed", XiaomiFlow.regionConfirmed)
            }
            val attempt = XiaomiFlow.attempt
            outState.putBoolean("xiaomiPendingLogin", attempt != null && !XiaomiFlow.lookingUp)
            outState.putBoolean("xiaomiPendingLookup", attempt != null && XiaomiFlow.lookingUp)
            outState.putBoolean("xiaomiInterrupted", XiaomiFlow.status == getString(R.string.xiaomi_session_lost))
        }
        outState.putString("face", faceName)
        outState.putString("app", appName)
        super.onSaveInstanceState(outState)
    }

    private fun dp(value: Int) = (value * resources.displayMetrics.density + 0.5f).toInt()
    // Stepped corners and hard edges echo the watch menu's native pixel tiles.
    private fun shape(color: Int, radius: Int = 0, stroke: Int? = null): Drawable = object : Drawable() {
        private val paint = Paint().apply { isAntiAlias = false }
        private fun block(canvas: Canvas, inset: Float, colorValue: Int) {
            val left = bounds.left + inset; val top = bounds.top + inset
            val right = bounds.right - inset; val bottom = bounds.bottom - inset
            val corner = dp(4).toFloat().coerceAtMost((right - left) / 4).coerceAtMost((bottom - top) / 4)
            if (right <= left || bottom <= top) return
            val path = Path().apply {
                moveTo(left + corner, top); lineTo(right - corner, top)
                lineTo(right - corner, top + dp(2)); lineTo(right - dp(2), top + dp(2))
                lineTo(right - dp(2), top + corner); lineTo(right, top + corner)
                lineTo(right, bottom - corner); lineTo(right - dp(2), bottom - corner)
                lineTo(right - dp(2), bottom - dp(2)); lineTo(right - corner, bottom - dp(2))
                lineTo(right - corner, bottom); lineTo(left + corner, bottom)
                lineTo(left + corner, bottom - dp(2)); lineTo(left + dp(2), bottom - dp(2))
                lineTo(left + dp(2), bottom - corner); lineTo(left, bottom - corner)
                lineTo(left, top + corner); lineTo(left + dp(2), top + corner)
                lineTo(left + dp(2), top + dp(2)); lineTo(left + corner, top + dp(2)); close()
            }
            paint.color = colorValue; canvas.drawPath(path, paint)
        }
        override fun draw(canvas: Canvas) {
            if (stroke != null) { block(canvas, 0f, stroke); block(canvas, dp(2).toFloat(), color) }
            else block(canvas, 0f, color)
        }
        override fun setAlpha(alpha: Int) { paint.alpha = alpha }
        override fun setColorFilter(filter: android.graphics.ColorFilter?) { paint.colorFilter = filter }
        @Deprecated("Deprecated in Android") override fun getOpacity() = PixelFormat.TRANSLUCENT
    }
    /** Draw the original icon on whole physical pixels, without bilinear filtering. */
    private inner class PixelIcon(resource: Int) : View(this) {
        private val bitmap = iconBitmaps.getOrPut(resource) {
            val info = BitmapFactory.Options().apply { inJustDecodeBounds = true; inScaled = false }
            BitmapFactory.decodeResource(resources, resource, info)
            val detailed = info.outWidth >= 512 || info.outHeight >= 512
            val options = BitmapFactory.Options().apply { inSampleSize = if (detailed) 8 else 1; inScaled = false }
            val decoded = requireNotNull(BitmapFactory.decodeResource(resources, resource, options))
            if (!detailed) decoded else {
                // Fit a whole-pixel grid even on mdpi displays.
                val gridSize = if (dp(54) < 64) 48 else 64
                val sampled = Bitmap.createScaledBitmap(decoded, gridSize, gridSize, false)
                val grid = sampled.copy(Bitmap.Config.ARGB_8888, true)
                if (sampled !== decoded) sampled.recycle()
                decoded.recycle()
                val pixels = IntArray(gridSize * gridSize)
                grid.getPixels(pixels, 0, gridSize, 0, 0, gridSize, gridSize)
                for (i in pixels.indices) pixels[i] = if (Color.alpha(pixels[i]) < 128) Color.TRANSPARENT else pixels[i] or (0xff shl 24)
                grid.setPixels(pixels, 0, gridSize, 0, 0, gridSize, gridSize)
                grid
            }
        }
        private val paint = Paint().apply { isAntiAlias = false; isFilterBitmap = false }
        override fun onDraw(canvas: Canvas) {
            super.onDraw(canvas)
            val scale = minOf(width / bitmap.width, height / bitmap.height).coerceAtLeast(1)
            val w = bitmap.width * scale; val h = bitmap.height * scale
            val left = (width - w) / 2; val top = (height - h) / 2
            canvas.drawBitmap(bitmap, null, Rect(left, top, left + w, top + h), paint)
        }
    }

    /** Scalable reconstruction of the watch wordmark for phone-sized screens. */
    private inner class Wordmark : View(this) {
        private val letterPaint = Paint().apply {
            color = white; typeface = pixel; textSize = 25f
            isAntiAlias = false; isFilterBitmap = false
        }
        private val mark = resources.getDrawable(R.drawable.tc_watch_mark, theme).mutate().apply {
            setBounds(0, 0, 190, 420)
        }
        override fun onDraw(canvas: Canvas) {
            super.onDraw(canvas)
            val leftText = "TIME"; val rightText = "CRAFT"
            val leftWidth = letterPaint.measureText(leftText); val rightWidth = letterPaint.measureText(rightText)
            val markWidth = 19f; val gap = 3f
            val designWidth = leftWidth + rightWidth + markWidth + gap * 2
            val designHeight = 42f
            val scale = minOf(width / designWidth, height / designHeight)
            val save = canvas.save()
            canvas.translate((width - designWidth * scale) / 2f, (height - designHeight * scale) / 2f)
            canvas.scale(scale, scale)
            val baseline = designHeight / 2f - (letterPaint.ascent() + letterPaint.descent()) / 2f
            canvas.drawText(leftText, 0f, baseline, letterPaint)
            canvas.drawText(rightText, leftWidth + markWidth + gap * 2, baseline, letterPaint)
            canvas.translate(leftWidth + gap, 0f)
            val markSave = canvas.save()
            canvas.scale(0.1f, 0.1f)
            mark.draw(canvas)
            canvas.restoreToCount(markSave)
            canvas.restoreToCount(save)
        }
    }

    /** Project watchface reference, dimmed and faded into the page color. */
    private fun worldBackdrop(): Drawable = object : Drawable() {
        private val bitmap = (resources.getDrawable(R.drawable.tc_world_reference, theme) as BitmapDrawable).bitmap
        private val picturePaint = Paint().apply { isFilterBitmap = false; isAntiAlias = false }
        private val shadePaint = Paint()
        override fun draw(canvas: Canvas) {
            if (bounds.width() <= 0 || bounds.height() <= 0) return
            val desiredRatio = bounds.width().toFloat() / bounds.height()
            val sourceTop = 160
            val sourceBottom = 430
            val sourceHeight = sourceBottom - sourceTop
            val cropHeight = minOf(sourceHeight, (bitmap.width / desiredRatio).toInt().coerceAtLeast(1))
            val cropWidth = minOf(bitmap.width, (sourceHeight * desiredRatio).toInt().coerceAtLeast(1))
            val x = (bitmap.width - cropWidth) / 2
            val y = sourceTop + (sourceHeight - cropHeight) / 2
            canvas.drawBitmap(bitmap, Rect(x, y, x + cropWidth, y + cropHeight), RectF(bounds), picturePaint)
            shadePaint.shader = LinearGradient(0f, bounds.top.toFloat(), 0f, bounds.bottom.toFloat(),
                intArrayOf(Color.argb(195, 25, 19, 34), Color.argb(210, 25, 19, 34), ink),
                floatArrayOf(0f, 0.58f, 1f), Shader.TileMode.CLAMP)
            canvas.drawRect(bounds, shadePaint)
        }
        override fun setAlpha(alpha: Int) { picturePaint.alpha = alpha }
        override fun setColorFilter(filter: android.graphics.ColorFilter?) { picturePaint.colorFilter = filter }
        @Deprecated("Deprecated in Android") override fun getOpacity() = PixelFormat.OPAQUE
    }

    private fun box(): LinearLayout = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
    private fun row(): LinearLayout = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
    private fun text(id: Int, size: Int, color: Int = white, heading: Boolean = false): TextView = TextView(this).apply {
        setText(id); textSize = size.toFloat(); setTextColor(color)
        typeface = if (heading) pixel else Typeface.create("sans-serif", Typeface.NORMAL)
        includeFontPadding = true
    }
    private fun textValue(value: String, size: Int, color: Int = white): TextView = TextView(this).apply {
        text = value; textSize = size.toFloat(); setTextColor(color); typeface = Typeface.create("sans-serif", Typeface.NORMAL)
    }
    private fun gap(parent: LinearLayout, height: Int) { parent.addView(View(this), LinearLayout.LayoutParams(1, dp(height))) }
    private fun go(target: String) { page = target; render() }

    private fun render() {
        attemptsLabel = null
        val root = FrameLayout(this).apply { setBackgroundColor(ink) }
        val backdrop = View(this).apply { visibility = View.GONE; background = worldBackdrop() }
        backdropView = backdrop
        root.addView(backdrop, FrameLayout.LayoutParams(-1, 1))
        val scroll = ScrollView(this).apply {
            isFillViewport = true
            setBackgroundColor(Color.TRANSPARENT)
            isVerticalScrollBarEnabled = false
            setOnApplyWindowInsetsListener { view, insets ->
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    val bars = insets.getInsets(WindowInsets.Type.systemBars() or WindowInsets.Type.displayCutout())
                    view.setPadding(bars.left, bars.top, bars.right, bars.bottom)
                } else {
                    @Suppress("DEPRECATION")
                    val cutout = insets.displayCutout
                    @Suppress("DEPRECATION")
                    view.setPadding(maxOf(insets.systemWindowInsetLeft, cutout?.safeInsetLeft ?: 0),
                        maxOf(insets.systemWindowInsetTop, cutout?.safeInsetTop ?: 0),
                        maxOf(insets.systemWindowInsetRight, cutout?.safeInsetRight ?: 0),
                        maxOf(insets.systemWindowInsetBottom, cutout?.safeInsetBottom ?: 0))
                }
                insets
            }
        }
        scroll.setOnScrollChangeListener { _, _, y, _, _ -> backdrop.translationY = -y.toFloat() }
        root.addView(scroll, FrameLayout.LayoutParams(-1, -1))
        currentScroll = scroll
        val content = box().apply { setPadding(dp(22), dp(12), dp(22), dp(28)) }
        scroll.addView(content)
        if (page == "home") home(content) else {
            top(content)
            when (page) {
                "install" -> install(content)
                "xiaomi" -> xiaomi(content)
                "face", "rpk" -> guide(content, page == "face")
                "update" -> update(content)
                "backup" -> backup(content)
                "parent" -> parent(content)
                "time", "content", "progress", "account" -> parentDetail(content, page)
                "purchase" -> purchase(content)
                else -> { page = "home"; home(content) }
            }
        }
        setContentView(root)
    }

    private fun top(parent: LinearLayout) {
        val back = text(R.string.back, 16, muted).apply {
            minHeight = dp(48); gravity = Gravity.CENTER_VERTICAL
            setCompoundDrawablesWithIntrinsicBounds(android.R.drawable.ic_media_previous, 0, 0, 0)
            compoundDrawablePadding = dp(8)
            contentDescription = getString(R.string.back)
            setOnClickListener { back() }
        }
        parent.addView(back)
        gap(parent, 12)
    }

    private fun header(parent: LinearLayout, title: Int, intro: Int) {
        parent.addView(text(R.string.coming_badge, 13, gold, true))
        gap(parent, 5)
        parent.addView(text(title, 34, white, true))
        gap(parent, 4)
        parent.addView(text(intro, 16, muted))
        gap(parent, 22)
    }

    private fun home(parent: LinearLayout) {
        val prefs = getSharedPreferences("companion_ui", MODE_PRIVATE)
        val expanded = prefs.getBoolean("intro_expanded", true)
        val brand = Wordmark().apply { contentDescription = getString(R.string.brand_description) }
        parent.addView(brand, LinearLayout.LayoutParams(-1, dp(if (expanded) 68 else 52)))
        val toggle = text(if (expanded) R.string.collapse_intro else R.string.expand_intro, 13, muted, true).apply {
            gravity = Gravity.END or Gravity.CENTER_VERTICAL
            minimumHeight = dp(48); isClickable = true; isFocusable = true
            setOnClickListener { prefs.edit().putBoolean("intro_expanded", !expanded).apply(); render() }
        }
        parent.addView(toggle)
        if (expanded) {
            val heroFrame = FrameLayout(this)
            val heroContent = box()
            heroFrame.addView(heroContent, FrameLayout.LayoutParams(-1, -2))
            val hero = row().apply { setPadding(0, dp(8), 0, dp(8)) }
            val words = box()
            words.addView(text(R.string.home_eyebrow, 13, gold, true))
            gap(words, 8)
            words.addView(text(R.string.home_title, 32, white, true))
            gap(words, 9)
            words.addView(text(R.string.home_body, 15, muted))
            gap(words, 16)
            words.addView(text(R.string.preview_badge, 12, green, true))
            hero.addView(words, LinearLayout.LayoutParams(0, -2, 1f))
            val artwork = ImageView(this).apply {
                setImageResource(R.drawable.tc_band_render_transparent)
                scaleType = ImageView.ScaleType.FIT_CENTER
                contentDescription = getString(R.string.watch_illustration)
            }
            val availableDp = resources.displayMetrics.widthPixels / resources.displayMetrics.density - 44
            val artWidth = (availableDp * 0.45f).toInt().coerceIn(112, 174)
            hero.addView(artwork, LinearLayout.LayoutParams(dp(artWidth), dp(artWidth * 270 / 174)))
            heroContent.addView(hero)
            button(heroContent, R.string.install_title) { go("install") }
            parent.addView(heroFrame)
            heroFrame.addOnLayoutChangeListener { _, _, _, _, _, _, _, _, _ ->
                val background = backdropView
                val scroll = currentScroll
                val installButton = heroContent.getChildAt(heroContent.childCount - 2)
                if (background != null && scroll != null && installButton != null) {
                    val buttonPosition = IntArray(2); val rootPosition = IntArray(2)
                    installButton.getLocationInWindow(buttonPosition)
                    (background.parent as? View)?.getLocationInWindow(rootPosition)
                    val end = (buttonPosition[1] - rootPosition[1] + installButton.height + scroll.scrollY).coerceAtLeast(1)
                    val params = background.layoutParams as FrameLayout.LayoutParams
                    if (params.height != end) { params.height = end; background.layoutParams = params }
                    background.visibility = View.VISIBLE
                }
            }
            gap(parent, 20)
        } else {
            gap(parent, 10)
        }
        parent.addView(text(R.string.section_your_timecraft, 15, gold, true))
        gap(parent, 10)
        action(parent, "01", R.string.xiaomi_title, R.string.xiaomi_subtitle, "xiaomi")
        action(parent, "02", R.string.update_title, R.string.update_subtitle, "update")
        action(parent, "02", R.string.backup_title, R.string.backup_subtitle, "backup")
        action(parent, "03", R.string.parent_title, R.string.parent_subtitle, "parent")
        action(parent, "04", R.string.purchase_title, R.string.purchase_subtitle, "purchase")
    }

    private fun action(parent: LinearLayout, number: String, title: Int, subtitle: Int, target: String) {
        val card = row().apply {
            background = if (target == "install") shape(Color.rgb(59, 120, 35), 0, Color.rgb(161, 206, 117)) else shape(panel, 0, edge)
            setPadding(dp(14), dp(12), dp(14), dp(12))
            minimumHeight = dp(76); isClickable = true; isFocusable = true
            setOnClickListener { if (target == "xiaomi") xiaomiBack = page; go(target) }
        }
        val iconRes = when (target) {
            "install" -> R.drawable.tc_icon_install
            "update" -> R.drawable.tc_icon_update_hd
            "backup" -> R.drawable.tc_icon_backup_hd
            "parent" -> R.drawable.tc_icon_parent_hd
            "purchase" -> R.drawable.tc_icon_purchase_hd
            "face", "time", "xiaomi" -> R.drawable.tc_watch_mark
            "rpk" -> R.drawable.tc_icon_app_hd
            "content" -> R.drawable.tc_icon_content_hd
            "progress" -> R.drawable.tc_icon_progress_hd
            "account" -> R.drawable.tc_icon_account_hd
            else -> null
        }
        if (iconRes == R.drawable.tc_watch_mark) {
            card.addView(ImageView(this).apply {
                setImageResource(iconRes); scaleType = ImageView.ScaleType.FIT_CENTER
                importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
            }, LinearLayout.LayoutParams(dp(54), dp(54)))
        } else if (iconRes != null) {
            card.addView(PixelIcon(iconRes).apply {
                importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
            }, LinearLayout.LayoutParams(dp(54), dp(54)))
        } else {
            card.addView(textValue(number, 17, gold).apply { gravity = Gravity.CENTER; typeface = pixel },
                LinearLayout.LayoutParams(dp(48), dp(48)))
        }
        val labels = box().apply { setPadding(dp(14), 0, dp(8), 0) }
        labels.addView(text(title, 20, white, true))
        labels.addView(text(subtitle, 13, if (target == "install") white else muted))
        card.addView(labels, LinearLayout.LayoutParams(0, -2, 1f))
        card.addView(textValue("›", 26, muted))
        parent.addView(card)
        gap(parent, 9)
    }

    private fun notice(parent: LinearLayout, message: Int) {
        parent.addView(text(message, 14, muted).apply {
            setPadding(dp(16), dp(14), dp(16), dp(14)); background = shape(Color.rgb(45, 37, 57), 0, edge)
        })
    }

    private fun disabled(parent: LinearLayout, label: Int) {
        parent.addView(Button(this).apply {
            setText(label); isAllCaps = false; textSize = 16f; minHeight = dp(54)
            isEnabled = false; setTextColor(Color.rgb(200, 209, 216))
            background = shape(Color.rgb(53, 65, 81), 14)
        }, LinearLayout.LayoutParams(-1, dp(56)))
        gap(parent, 10)
    }

    private fun button(parent: LinearLayout, label: Int, click: () -> Unit) {
        parent.addView(Button(this).apply {
            setText(label); isAllCaps = false; textSize = 16f; minHeight = dp(56)
            setTextColor(ink); typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            background = shape(green, 14); setOnClickListener { click() }
        }, LinearLayout.LayoutParams(-1, -2))
        gap(parent, 10)
    }

    private fun install(parent: LinearLayout) {
        header(parent, R.string.install_title, R.string.install_intro)
        action(parent, "01", R.string.face_title, R.string.face_subtitle, "face")
        action(parent, "02", R.string.rpk_title, R.string.rpk_subtitle, "rpk")
        gap(parent, 10); notice(parent, R.string.preview_notice)
    }

    private fun step(parent: LinearLayout, n: String, title: Int, subtitle: Int) {
        val line = row().apply { setPadding(0, dp(8), 0, dp(8)); gravity = Gravity.TOP }
        line.addView(textValue(n, 16, gold).apply { typeface = pixel; gravity = Gravity.CENTER }, LinearLayout.LayoutParams(dp(38), dp(40)))
        val labels = box().apply { setPadding(dp(10), 0, 0, 0) }
        labels.addView(text(title, 21, white, true))
        labels.addView(text(subtitle, 14, muted))
        line.addView(labels, LinearLayout.LayoutParams(0, -2, 1f)); parent.addView(line)
    }

    private fun guide(parent: LinearLayout, face: Boolean) {
        header(parent, if (face) R.string.face_title else R.string.rpk_title, R.string.guide_intro)
        step(parent, "01", R.string.guide_step_one, R.string.guide_step_one_sub)
        step(parent, "02", R.string.guide_step_two, R.string.guide_step_two_sub)
        step(parent, "03", R.string.guide_step_three, R.string.guide_step_three_sub)
        gap(parent, 20)
        button(parent, R.string.connect_button) { xiaomiBack = page; go("xiaomi") }
        parent.addView(text(R.string.connect_disabled, 13, muted))
        gap(parent, 18)
        button(parent, if (face) R.string.choose_face else R.string.choose_rpk) { selectFile(face) }
        val name = if (face) faceName else appName
        parent.addView(if (name == null) text(R.string.file_not_selected, 14, muted) else
            textValue(getString(R.string.selected_file, name), 14, muted).apply { maxLines = 2; ellipsize = TextUtils.TruncateAt.END })
        gap(parent, 18)
        disabled(parent, R.string.install_button)
        parent.addView(text(R.string.install_disabled, 13, muted))
    }

    private fun xiaomi(parent: LinearLayout) {
        header(parent, R.string.xiaomi_title, R.string.xiaomi_intro)
        val setup = XiaomiFlow.setup
        val device = setup.device()
        statusCard(parent, R.string.xiaomi_band_label,
            if (device == null) R.string.xiaomi_no_band else R.string.xiaomi_band_selected,
            if (device == null) R.string.xiaomi_band_hint else R.string.xiaomi_band_selected_hint)
        if (device != null) {
            parent.addView(textValue(device.name, 16, white)); gap(parent, 12)
        }
        if (setup.busy()) disabled(parent, R.string.xiaomi_choose_band)
        else button(parent, R.string.xiaomi_choose_band) { choosePairedBand() }
        gap(parent, 6)
        parent.addView(textValue(if (XiaomiFlow.regionConfirmed)
            getString(R.string.xiaomi_region_value, XiaomiFlow.region.uppercase())
            else getString(R.string.xiaomi_region_required), 16, white)); gap(parent, 8)
        val regionButton = if (XiaomiFlow.regionConfirmed) R.string.xiaomi_region_button else R.string.xiaomi_choose_region
        if (setup.busy()) disabled(parent, regionButton)
        else button(parent, regionButton) { chooseRegion() }
        gap(parent, 8)
        if (setup.busy()) {
            disabled(parent, R.string.xiaomi_sign_in)
            notice(parent, R.string.xiaomi_working)
        } else {
            button(parent, R.string.xiaomi_sign_in) { beginXiaomiLogin() }
            attemptsLabel = textValue(getString(R.string.xiaomi_attempts_left,
                LoginAttemptStore.available(this, System.currentTimeMillis())), 14, muted)
            parent.addView(attemptsLabel); gap(parent, 8)
            val status = XiaomiFlow.status
            if (status != null) { gap(parent, 8); parent.addView(textValue(status, 15, white)); gap(parent, 12) }
            if (setup.hasKey()) notice(parent, R.string.xiaomi_success_note)
            else notice(parent, R.string.xiaomi_login_notice)
        }
    }

    @SuppressLint("MissingPermission")
    private fun choosePairedBand() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.BLUETOOTH_CONNECT), BLUETOOTH_PERMISSION)
            return
        }
        val adapter = getSystemService(BluetoothManager::class.java)?.adapter
        if (adapter == null || !adapter.isEnabled) {
            XiaomiFlow.status = getString(R.string.xiaomi_turn_on_bluetooth); render(); return
        }
        val devices = runCatching { adapter.bondedDevices.filter { it.name?.startsWith("Xiaomi Smart Band 10") == true } }
            .getOrElse { XiaomiFlow.status = getString(R.string.xiaomi_bluetooth_error); render(); return }
            .sortedBy { it.name ?: "" }
        if (devices.isEmpty()) { XiaomiFlow.status = getString(R.string.xiaomi_no_paired); render(); return }
        val baseNames = devices.map { (it.name ?: getString(R.string.xiaomi_band_selected)).take(80) }
        val names = devices.mapIndexed { i, device ->
            if (baseNames.count { it == baseNames[i] } > 1) "${baseNames[i]} · ${i + 1} · ${device.address.takeLast(5)}"
            else baseNames[i]
        }.toTypedArray()
        AlertDialog.Builder(this).setTitle(R.string.xiaomi_choose_band).setItems(names) { _, i ->
            val device = devices[i]
            XiaomiFlow.setup.select(device.address, names[i], XiaomiFlow.region)
            XiaomiFlow.status = null; render()
        }.setNegativeButton(android.R.string.cancel, null).show()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, results)
        if (requestCode == BLUETOOTH_PERMISSION) {
            XiaomiFlow.status = getString(if (results.firstOrNull() == PackageManager.PERMISSION_GRANTED)
                R.string.xiaomi_permission_granted else R.string.xiaomi_permission_denied)
            if (page == "xiaomi") render()
        }
    }

    private fun chooseRegion() {
        val regions = arrayOf("de", "cn", "sg", "ru", "us", "i2")
        val choices = arrayOf(getString(R.string.xiaomi_region_europe), "CN", "SG", "RU", "US", "I2")
        AlertDialog.Builder(this).setTitle(R.string.xiaomi_choose_region).setSingleChoiceItems(choices,
            regions.indexOf(XiaomiFlow.region)) { dialog, index ->
            XiaomiFlow.region = regions[index]
            XiaomiFlow.regionConfirmed = true
            XiaomiFlow.setup.device()?.let { XiaomiFlow.setup.select(it.address, it.name, XiaomiFlow.region) }
            XiaomiFlow.status = null; dialog.dismiss(); render()
        }.setNegativeButton(android.R.string.cancel, null).show()
    }

    @SuppressLint("MissingPermission")
    private fun beginXiaomiLogin() {
        val selected = XiaomiFlow.setup.device()
        if (selected == null) { XiaomiFlow.status = getString(R.string.xiaomi_select_first); render(); return }
        if (!XiaomiFlow.regionConfirmed) { XiaomiFlow.status = getString(R.string.xiaomi_region_required); render(); return }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
            XiaomiFlow.status = getString(R.string.xiaomi_permission_denied); render(); return
        }
        val adapter = getSystemService(BluetoothManager::class.java)?.adapter
        if (adapter == null || !adapter.isEnabled) {
            XiaomiFlow.status = getString(R.string.xiaomi_turn_on_bluetooth); render(); return
        }
        val stillPaired = runCatching { adapter.bondedDevices.any { it.address.equals(selected.address, true) } }.getOrDefault(false)
        if (!stillPaired) { XiaomiFlow.status = getString(R.string.xiaomi_pairing_changed); render(); return }
        val now = System.currentTimeMillis()
        val wait = LoginAttemptStore.waitMillis(this, now)
        if (wait > 0) {
            XiaomiFlow.status = getString(R.string.xiaomi_cooldown, (wait - 1) / 3_600_000 + 1)
            render(); return
        }
        val attempt = XiaomiFlow.setup.begin() ?: return
        when (val result = LoginAttemptStore.begin(this, now)) {
            is LoginAttemptStore.Result.Limited -> {
                XiaomiFlow.setup.fail(attempt)
                XiaomiFlow.status = getString(R.string.xiaomi_cooldown, (result.waitMillis - 1) / 3_600_000 + 1)
                render(); return
            }
            LoginAttemptStore.Result.StorageFailure -> {
                XiaomiFlow.setup.fail(attempt); XiaomiFlow.status = getString(R.string.xiaomi_cooldown_error)
                render(); return
            }
            LoginAttemptStore.Result.Recorded -> Unit
        }
        XiaomiFlow.attempt = attempt
        XiaomiFlow.status = null
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(Intent(this, XiaomiLoginActivity::class.java), XIAOMI_LOGIN)
            XiaomiFlow.setup.loginStarted(attempt)
        } catch (_: Exception) {
            XiaomiFlow.setup.fail(attempt); XiaomiFlow.attempt = null
            XiaomiFlow.status = getString(R.string.xiaomi_open_error); render()
        }
    }

    private fun finishXiaomiLogin(resultCode: Int, data: Intent?) {
        val attempt = XiaomiFlow.attempt
        if (attempt == null) {
            XiaomiFlow.status = getString(R.string.xiaomi_session_lost)
            if (page == "xiaomi") render()
            return
        }
        if (XiaomiFlow.lookingUp) return
        if (resultCode != RESULT_OK || data == null) {
            XiaomiFlow.attempt = null
            XiaomiFlow.setup.fail(attempt); XiaomiFlow.status = getString(R.string.xiaomi_cancelled); render(); return
        }
        XiaomiFlow.lookingUp = true
        val user = data.getStringExtra("user").orEmpty()
        val pass = data.getStringExtra("pass").orEmpty()
        val cuser = data.getStringExtra("cuser").orEmpty()
        val success = getString(R.string.xiaomi_key_ready)
        val genericFailure = getString(R.string.xiaomi_key_failed)
        thread(name = "timecraft-xiaomi-lookup") {
            try {
                val key = CloudLogin().keyFor(user, pass, cuser, attempt.device.address, attempt.device.region)
                if (XiaomiFlow.setup.complete(attempt, key)) XiaomiFlow.status = success
                else { XiaomiFlow.setup.fail(attempt); XiaomiFlow.status = genericFailure }
            } catch (e: CloudFailure) {
                XiaomiFlow.setup.fail(attempt)
                XiaomiFlow.status = "$genericFailure ${XiaomiDiagnostic.describe(e)}"
            } catch (_: Exception) {
                XiaomiFlow.setup.fail(attempt); XiaomiFlow.status = genericFailure
            }
            synchronized(XiaomiFlow) {
                XiaomiFlow.attempt = null
                XiaomiFlow.lookingUp = false
            }
            refreshActive()
        }
        render()
    }

    private fun update(parent: LinearLayout) {
        header(parent, R.string.update_title, R.string.update_intro)
        statusCard(parent, R.string.version_status_label, R.string.version_unknown, R.string.version_status_sub)
        for (label in listOf(R.string.version_installed, R.string.version_release_date)) {
            val line = row().apply { background = shape(panel, 0, edge); setPadding(dp(16), dp(16), dp(16), dp(16)); minimumHeight = dp(62) }
            line.addView(text(label, 20, white, true), LinearLayout.LayoutParams(0, -2, 1f))
            line.addView(textValue("—", 20, muted)); parent.addView(line); gap(parent, 8)
        }
        gap(parent, 10); notice(parent, R.string.update_note)
    }

    private fun statusCard(parent: LinearLayout, label: Int, title: Int, subtitle: Int) {
        val card = box().apply { background = shape(panel, 18, edge); setPadding(dp(18), dp(18), dp(18), dp(18)) }
        card.addView(text(label, 13, gold, true)); gap(card, 6)
        card.addView(text(title, 23, white, true)); gap(card, 4)
        card.addView(text(subtitle, 14, muted)); parent.addView(card); gap(parent, 20)
    }

    private fun backup(parent: LinearLayout) {
        header(parent, R.string.backup_title, R.string.backup_intro)
        statusCard(parent, R.string.backup_status_label, R.string.backup_status, R.string.backup_status_sub)
        disabled(parent, R.string.backup_create); disabled(parent, R.string.backup_restore)
        notice(parent, R.string.backup_notice)
    }

    private fun parent(parent: LinearLayout) {
        header(parent, R.string.parent_title, R.string.parent_intro)
        action(parent, "01", R.string.parent_time, R.string.parent_time_sub, "time")
        action(parent, "02", R.string.parent_content, R.string.parent_content_sub, "content")
        action(parent, "03", R.string.parent_progress, R.string.parent_progress_sub, "progress")
        action(parent, "04", R.string.parent_account, R.string.parent_account_sub, "account")
        gap(parent, 10); notice(parent, R.string.parent_notice)
    }

    private fun parentDetail(parent: LinearLayout, which: String) {
        val title = when (which) { "time" -> R.string.parent_time; "content" -> R.string.parent_content
            "progress" -> R.string.parent_progress; else -> R.string.parent_account }
        header(parent, title, R.string.settings_unavailable)
        val rows = when (which) {
            "time" -> listOf(R.string.setting_play, R.string.setting_break, R.string.setting_limit, R.string.setting_quiet, R.string.setting_sleep_start, R.string.setting_sleep_end, R.string.setting_pause, R.string.setting_pause_duration)
            "content" -> listOf(R.string.setting_academy, R.string.section_mine, R.string.section_chop, R.string.section_fishing, R.string.section_farm, R.string.section_walk, R.string.section_workshop, R.string.section_backpack, R.string.section_pets, R.string.section_home, R.string.section_hero, R.string.section_worlds, R.string.section_chest, R.string.section_quests, R.string.section_trophies, R.string.section_market, R.string.section_encyclopedia)
            "progress" -> listOf(R.string.period_today, R.string.period_week, R.string.period_month, R.string.period_year, R.string.period_all, R.string.setting_played, R.string.setting_activity)
            else -> listOf(R.string.setting_city, R.string.setting_pin)
        }
        rows.forEach { id ->
            val line = row().apply { background = shape(panel, 14, edge); setPadding(dp(16), dp(16), dp(16), dp(16)); minimumHeight = dp(62) }
            line.addView(text(id, 20, white, true), LinearLayout.LayoutParams(0, -2, 1f))
            line.addView(textValue("—", 20, muted)); parent.addView(line); gap(parent, 8)
        }
        gap(parent, 10); notice(parent, R.string.parent_notice)
    }

    private fun purchase(parent: LinearLayout) {
        header(parent, R.string.purchase_title, R.string.purchase_intro)
        statusCard(parent, R.string.purchase_status_label, R.string.purchase_status, R.string.purchase_status_sub)
        disabled(parent, R.string.restore_purchase); notice(parent, R.string.purchase_notice)
    }

    private fun selectFile(face: Boolean) {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*")
        @Suppress("DEPRECATION")
        startActivityForResult(intent, if (face) 101 else 102)
    }

    @Deprecated("Activity result API is sufficient for this preview")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == XIAOMI_LOGIN) { finishXiaomiLogin(resultCode, data); return }
        if (resultCode != RESULT_OK || requestCode !in 101..102) return
        val uri = data?.data ?: return
        val name = displayName(uri)
        val extension = if (requestCode == 101) ".face" else ".rpk"
        if (!name.endsWith(extension, ignoreCase = true)) {
            android.widget.Toast.makeText(this, getString(R.string.file_wrong_type, extension), android.widget.Toast.LENGTH_LONG).show()
            return
        }
        val shownName = if (name.length > 100) name.take(90) + "…" + extension else name
        if (requestCode == 101) faceName = shownName else appName = shownName
        val previousScroll = currentScroll?.scrollY ?: 0
        render()
        currentScroll?.post { currentScroll?.scrollTo(0, previousScroll) }
    }

    private fun displayName(uri: Uri): String = runCatching {
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { cursor ->
            if (cursor.moveToFirst()) cursor.getString(0) else null
        }
    }.getOrNull()?.takeIf { it.isNotBlank() } ?: getString(R.string.file_not_accessible)

    private fun back() {
        page = when (page) {
            "face", "rpk" -> "install"
            "xiaomi" -> xiaomiBack
            "time", "content", "progress", "account" -> "parent"
            else -> "home"
        }
        render()
    }

    @Deprecated("Uses the platform back button for this preview")
    override fun onBackPressed() { if (page == "home") super.onBackPressed() else back() }
}
