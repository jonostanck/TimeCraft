package com.timecraft.probe

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.text.InputType
import android.view.View
import android.view.WindowInsets
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import java.io.IOException
import java.io.ByteArrayOutputStream
import java.security.MessageDigest
import java.util.Collections
import kotlin.concurrent.thread

/**
 * Probe 0.8: diagnostic login and experimental face / app installation with an existing key.
 * The typed account number and key stay in this screen: not saved, not logged.
 */
@SuppressLint("MissingPermission", "SetTextI18n") // asked for in act(); a test screen, not a product
class MainActivity : Activity() {
    private val bt by lazy { getSystemService(BluetoothManager::class.java).adapter }
    private lateinit var out: TextView
    private lateinit var buttons: List<Button>
    private lateinit var keyInput: EditText
    private lateinit var regionInput: EditText
    private val found = Collections.synchronizedMap(LinkedHashMap<String, BluetoothDevice>())
    private val perms = if (Build.VERSION.SDK_INT >= 31) arrayOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
        else arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)

    private val seen = object : BroadcastReceiver() {
        @Suppress("DEPRECATION")
        override fun onReceive(c: Context, i: Intent) {
            val d: BluetoothDevice = i.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE) ?: return
            if (isBand(d) && found.put(d.address, d) == null) log("znaleziona: ${d.name}")
        }
    }

    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        val col = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        fun button(s: String, fn: () -> Unit) = Button(this).apply {
            text = s; isAllCaps = false; textSize = 18f
            setOnClickListener { fn() }
            col.addView(this)
        }
        fun input(h: String) = EditText(this).apply {
            hint = h; isSingleLine = true
            inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS
            importantForAutofill = View.IMPORTANT_FOR_AUTOFILL_NO
            col.addView(this)
        }
        val account = input("Numer konta Xiaomi (same cyfry)")
        val ask = button("A. Zapytaj o parowanie") { val id = account.text.toString().trim(); act { pairing(id) } }
        val key = input("Klucz opaski (32 znaki)")
        key.inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD or InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS
        keyInput = key
        regionInput = input("Region Xiaomi (np. de)").apply { setText("de") }
        val cloud = button("Pobierz klucz z konta Xiaomi") {
            if (ready()) {
                when (val result = LoginAttemptStore.begin(this, System.currentTimeMillis())) {
                    is LoginAttemptStore.Result.Limited ->
                        log("Kolejna próba logowania będzie możliwa za ${(result.waitMillis - 1) / 3_600_000 + 1} godz.")
                    LoginAttemptStore.Result.StorageFailure -> log("Nie można zapisać limitu prób.")
                    LoginAttemptStore.Result.Recorded -> {
                        keyInput.text.clear()
                        @Suppress("DEPRECATION")
                        startActivityForResult(Intent(this, XiaomiLoginActivity::class.java), 12)
                    }
                }
            }
        }
        val login = button("B. Zaloguj kluczem") { val k = key.text.toString(); act { login(k) } }
        val face = button("C. Wgraj tarczę .face") { chooseFile(10) }
        val app = button("D. Wgraj aplikację .rpk") { chooseFile(11) }
        buttons = listOf(ask, cloud, login, face, app)
        button("Wyślij wynik") {
            startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, out.text.toString()), null))
        }
        out = TextView(this).apply { textSize = 15f; setTextIsSelectable(true); setPadding(0, 24, 0, 0) }
        col.addView(out)
        val scroll = ScrollView(this).apply { addView(col) }
        scroll.setOnApplyWindowInsetsListener { v, i ->
            if (Build.VERSION.SDK_INT >= 30) i.getInsets(WindowInsets.Type.systemBars()).let { v.setPadding(32, it.top + 16, 32, it.bottom + 16) }
            i
        }
        setContentView(scroll)
        log("TC PHONE TEST 0.8, Android ${Build.VERSION.RELEASE}")
        registerReceiver(seen, IntentFilter(BluetoothDevice.ACTION_FOUND))
    }

    override fun onDestroy() { unregisterReceiver(seen); super.onDestroy() }

    private fun log(s: String) = runOnUiThread { out.append(s + "\n") }

    private fun isBand(d: BluetoothDevice) = d.name?.startsWith("Xiaomi Smart Band 10") == true

    private fun ready(): Boolean {
        if (perms.any { checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED }) {
            log("Zgódź się na Bluetooth i naciśnij jeszcze raz.")
            requestPermissions(perms, 1)
            return false
        }
        if (bt?.isEnabled != true) { log("Włącz Bluetooth i naciśnij jeszcze raz."); return false }
        return true
    }

    private fun act(job: () -> Unit) {
        if (!ready()) return
        buttons.forEach { it.isEnabled = false }
        thread {
            try { job() } catch (_: Exception) { log("KONIEC: operacja nie powiodła się") }
            runOnUiThread { buttons.forEach { it.isEnabled = true } }
        }
    }

    private fun band(): BluetoothDevice? {
        val paired = bt.bondedDevices.filter(::isBand)
        log("sparowane opaski: ${paired.size}")
        paired.forEach { log("  ${it.name}, typ ${it.type}") }
        paired.firstOrNull { it.type != BluetoothDevice.DEVICE_TYPE_LE }?.let { return it }
        log("szukam w pobliżu (do 15 s)...")
        bt.startDiscovery()
        for (i in 1..30) { Thread.sleep(500); if (found.isNotEmpty()) break }
        bt.cancelDiscovery()
        return synchronized(found) { found.values.firstOrNull() } ?: paired.firstOrNull()
    }

    private fun <T> session(use: (Link) -> T): T? {
        val dev = band()
        if (dev == null) { log("NIE WIDZĘ OPASKI"); return null }
        return Link(dev, ::log).use { link ->
            link.open()
            link.send(Session.START)
            link.wait(10_000) { f -> f.data.takeIf { f.type == Frame.CMD && it.isNotEmpty() && it[0].toInt() == 2 } }
                ?: throw IOException("session: no answer")
            use(link)
        }
    }

    private fun pairing(id: String) {
        log("\n--- A. PAROWANIE (${if (id.isEmpty()) "bez numeru konta" else "z numerem konta"})")
        session { link ->
            val user = MessageDigest.getInstance("MD5").digest(id.ifEmpty { "timecraft" }.toByteArray())
            link.sendData(Bind.start(user, "TimeCraft"))
            log("pairing: " + (link.wait(15_000) { f -> if (f.type == Frame.DATA) Bind.answer(f.data) else null } ?: "no answer"))
        }
    }

    private fun login(text: String) {
        log("\n--- B. LOGOWANIE")
        val hex = text.filterNot { it.isWhitespace() }.removePrefix("0x")
        if (!hex.matches(Regex("[0-9a-fA-F]{32}"))) return log("Klucz musi mieć 32 znaki: cyfry i litery a-f.")
        val key = hex.chunked(2).map { it.toInt(16).toByte() }.toByteArray()
        for (appFirst in listOf(true, false)) {
            val done = session { link ->
                val band = Band(link, ::log)
                if (!band.login(key, appFirst)) return@session false
                log("ZALOGOWANO, order ${if (appFirst) "app+band" else "band+app"}")
                fun step(name: String, fn: () -> Any?) = log("$name: " + try { fn() } catch (e: Exception) { "ERR ${e.message}" })
                step("battery %") { band.battery() }
                step("faces") { band.faces() }
                step("apps") { band.apps() }
                log("Teraz otwórz na opasce aplikację TC Backup Test (masz 90 s)")
                log(if (band.talk(packageName, 90_000)) "WYMIANA DANYCH DZIAŁA" else "wymiana danych: cisza")
                true
            }
            if (done != false) return
        }
    }

    private fun chooseFile(request: Int) {
        if (!ready()) return
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*")
        @Suppress("DEPRECATION")
        startActivityForResult(intent, request)
    }

    @Deprecated("Activity result API is sufficient for this test screen")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (resultCode == RESULT_OK && requestCode == 12 && data != null) {
            val user = data.getStringExtra("user").orEmpty()
            val pass = data.getStringExtra("pass").orEmpty()
            val cuser = data.getStringExtra("cuser").orEmpty()
            val region = regionInput.text.toString().trim().lowercase()
            act {
                try {
                    val device = band()
                    if (device == null) {
                        log("Nie widzę opaski. Sprawdź Bluetooth i spróbuj ponownie.")
                        return@act
                    }
                    val key = CloudLogin().keyFor(user, pass, cuser, device.address, region)
                    runOnUiThread { keyInput.setText(key) }
                    log("Klucz pobrany. Możesz wybrać plik do instalacji.")
                } catch (e: CloudFailure) {
                    log("Nie udało się pobrać klucza. ${e.message}")
                } catch (_: Exception) {
                    log("Nie udało się pobrać klucza. Sprawdź konto, region i połączenie z internetem.")
                }
            }
            return
        }
        val uri = data?.data ?: return
        if (resultCode != RESULT_OK || requestCode !in 10..11) return
        val text = keyInput.text.toString()
        act { install(uri, requestCode == 10, text) }
    }

    private fun readFile(uri: Uri): ByteArray = contentResolver.openInputStream(uri)?.use { input ->
        val out = ByteArrayOutputStream()
        val buf = ByteArray(8192)
        while (true) {
            val n = input.read(buf)
            if (n < 0) break
            require(out.size() + n <= 8 * 1024 * 1024) { "Plik przekracza 8 MiB" }
            out.write(buf, 0, n)
        }
        out.toByteArray()
    } ?: throw IOException("Nie można otworzyć pliku")

    private fun install(uri: Uri, face: Boolean, text: String) {
        val hex = text.filterNot { it.isWhitespace() }.removePrefix("0x")
        require(hex.matches(Regex("[0-9a-fA-F]{32}"))) { "Podaj klucz opaski: 32 znaki 0-9 i a-f" }
        val data = readFile(uri)
        val file = if (face) InstallFile.face(data) else InstallFile.app(data)
        val key = hex.chunked(2).map { it.toInt(16).toByte() }.toByteArray()
        log("Instalowanie ${if (face) "tarczy" else "aplikacji"}: ${data.size} B")
        var authenticated = false
        for (appFirst in listOf(true, false)) {
            val done = session { link ->
                val band = Band(link, ::log)
                if (!band.login(key, appFirst)) return@session false
                authenticated = true
                val installer = Installer(band, ::log)
                if (face) installer.installFace(file, data) else installer.installApp(file, data)
                log("INSTALACJA POTWIERDZONA NA LIŚCIE OPASKI")
                true
            }
            if (done != false || authenticated) return
        }
        throw IOException("Nie udało się zalogować do opaski")
    }
}
