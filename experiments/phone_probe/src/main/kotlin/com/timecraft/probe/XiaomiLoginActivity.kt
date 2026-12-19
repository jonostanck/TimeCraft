package com.timecraft.probe

import android.annotation.SuppressLint
import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.net.Uri
import android.net.http.SslError
import android.os.Bundle
import android.webkit.SslErrorHandler
import android.webkit.CookieManager
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebView
import android.webkit.WebViewClient
import android.webkit.WebStorage
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast

/** Experimental login: no JavaScript bridge or page logging. */
class XiaomiLoginActivity : Activity() {
    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        // Never silently reload a login attempt after process recreation.
        if (state != null) { setResult(RESULT_CANCELED); finish(); return }
        val layout = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        val status = TextView(this).apply {
            text = "Stan logowania: otwieranie strony Xiaomi"
            setPadding(16, 16, 16, 16)
            textSize = 16f
            setTextIsSelectable(true)
        }
        layout.addView(status)
        var failed = false
        val web = WebView(this).apply {
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            @Suppress("DEPRECATION")
            settings.saveFormData = false
            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                    val uri = request?.url ?: return true
                    if (allowed(uri)) return false
                    if (request.isForMainFrame) {
                        failed = true
                        status.text = "Stan logowania: zablokowano nieobsługiwane przekierowanie"
                    }
                    return true
                }

                override fun onPageStarted(view: WebView?, url: String?, favicon: Bitmap?) {
                    failed = false
                    status.text = "Stan logowania: wczytywanie strony"
                }

                override fun onPageFinished(view: WebView?, url: String?) {
                    if (failed) return
                    val cookies = CookieManager.getInstance().getCookie("https://account.xiaomi.com").orEmpty()
                    val names = cookies.split(';').map { it.trim().substringBefore('=') }.toSet()
                    status.text = if ("userId" in names && "passToken" in names)
                        "Stan logowania: dane sesji dostępne — naciśnij Kontynuuj"
                    else "Stan logowania: strona wczytana; dane sesji jeszcze niedostępne"
                }

                override fun onReceivedError(view: WebView?, request: WebResourceRequest?, error: WebResourceError?) {
                    if (request?.isForMainFrame == true) {
                        failed = true
                        status.text = "Stan logowania: błąd strony (${error?.errorCode ?: "?"})"
                    }
                }

                override fun onReceivedHttpError(view: WebView?, request: WebResourceRequest?, response: WebResourceResponse?) {
                    if (request?.isForMainFrame == true) {
                        failed = true
                        status.text = "Stan logowania: serwer zwrócił HTTP ${response?.statusCode ?: 0}"
                    }
                }

                override fun onReceivedSslError(view: WebView?, handler: SslErrorHandler?, error: SslError?) {
                    handler?.cancel()
                    failed = true
                    status.text = "Stan logowania: błąd bezpiecznego połączenia"
                }
            }
        }
        layout.addView(web, LinearLayout.LayoutParams(-1, 0, 1f))
        layout.addView(Button(this).apply {
            text = "Kontynuuj po zalogowaniu"
            setOnClickListener {
                val cookies = CookieManager.getInstance().getCookie("https://account.xiaomi.com").orEmpty()
                    .split(';').mapNotNull { item ->
                        val pair = item.trim().split('=', limit = 2)
                        if (pair.size == 2) pair[0] to pair[1] else null
                    }.toMap()
                val user = cookies["userId"].orEmpty()
                val pass = cookies["passToken"].orEmpty()
                if (user.isBlank() || pass.isBlank()) {
                    status.text = "Stan logowania: dane sesji jeszcze niedostępne"
                    Toast.makeText(this@XiaomiLoginActivity, "Dokończ logowanie Xiaomi", Toast.LENGTH_LONG).show()
                } else {
                    CookieManager.getInstance().removeAllCookies(null)
                    setResult(RESULT_OK, Intent().putExtra("user", user).putExtra("pass", pass)
                        .putExtra("cuser", cookies["cUserId"].orEmpty()))
                    finish()
                }
            }
        })
        setContentView(layout)
        CookieManager.getInstance().setAcceptCookie(true)
        web.loadUrl("https://account.xiaomi.com/pass/serviceLogin?sid=miothealth&_locale=en_US")
    }

    private fun allowed(uri: Uri): Boolean {
        val host = uri.host?.lowercase() ?: return false
        return uri.scheme == "https" && uri.userInfo == null && (uri.port == -1 || uri.port == 443) &&
            (host == "account.xiaomi.com" || host == "sts-hlth.io.mi.com" || host == "hlth.io.mi.com")
    }

    override fun onDestroy() {
        CookieManager.getInstance().removeAllCookies(null)
        WebStorage.getInstance().deleteAllData()
        super.onDestroy()
    }
}
