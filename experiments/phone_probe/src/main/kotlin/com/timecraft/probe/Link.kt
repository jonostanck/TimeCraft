package com.timecraft.probe

import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothSocket
import java.io.Closeable
import java.io.IOException
import java.util.UUID
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit
import kotlin.concurrent.thread

/** One connection to the band: frames out, frames in, every data frame acknowledged in order. */
@SuppressLint("MissingPermission") // the activity asks for it first
class Link(private val dev: BluetoothDevice, private val log: (String) -> Unit) : Closeable {
    private lateinit var socket: BluetoothSocket
    private val inbox = LinkedBlockingQueue<Frame>()
    private val acks = LinkedBlockingQueue<Frame>()
    private var seq = 0
    private var expected = 0

    private fun channel(n: Int) = // hidden in the SDK; only tried when the service lookup fails
        BluetoothDevice::class.java.getMethod("createRfcommSocket", Int::class.javaPrimitiveType).invoke(dev, n) as BluetoothSocket

    fun open() {
        val ways = listOf<Pair<String, () -> BluetoothSocket>>(
            "SPP service" to { dev.createRfcommSocketToServiceRecord(SPP) },
            "channel 1" to { channel(1) },
            "channel 5" to { channel(5) },
        )
        for ((name, make) in ways) {
            var s: BluetoothSocket? = null
            try {
                s = make()
                s.connect()
                socket = s
                log("connect, $name: OK")
                thread(isDaemon = true) { read() }
                return
            } catch (e: Exception) {
                log("connect, $name: ${e.cause?.message ?: e.message}")
                runCatching { s?.close() }
            }
        }
        throw IOException("no way to connect")
    }

    private fun read() {
        val reader = FrameReader()
        val buf = ByteArray(4096)
        try {
            while (true) {
                val n = socket.inputStream.read(buf)
                if (n < 0) break
                for (f in reader.feed(buf.copyOf(n))) {
                    if (f.type == Frame.DATA) {
                        val fresh = f.seq == expected
                        if (fresh) expected = expected + 1 and 0xFF
                        send(Frame(Frame.ACK, (expected - 1) and 0xFF, ByteArray(0)))
                        if (!fresh) continue // sent again or out of order
                    }
                    if (f.type == Frame.ACK || f.type == Frame.NAK) { acks.put(f); continue }
                    inbox.put(f)
                }
            }
        } catch (e: IOException) {
            // ended: by us or by the band
        }
        inbox.put(END)
    }

    @Synchronized
    fun send(f: Frame) { socket.outputStream.write(f.encode()) }

    @Synchronized
    fun sendData(l2: ByteArray): Int {
        val number = seq
        send(Frame(Frame.DATA, number, l2))
        seq = seq + 1 and 0xFF
        return number
    }

    /** One outstanding bulk frame, waiting for the band's acknowledgement. */
    fun sendBulk(parts: List<ByteArray>, progress: (Int, Int) -> Unit) {
        for ((index, part) in parts.withIndex()) {
            acks.clear()
            val payload = bytes(2, 1) + part
            val number = sendData(payload)
            var acknowledged = false
            for (attempt in 0..2) {
                val deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(15)
                while (true) {
                    val remaining = deadline - System.nanoTime()
                    if (remaining <= 0) break
                    val ack = acks.poll(remaining, TimeUnit.NANOSECONDS) ?: break
                    if (ack.type == Frame.ACK && ack.seq == number) { acknowledged = true; break }
                    if (ack.type == Frame.NAK && ack.seq == number) break
                }
                if (acknowledged) break
                if (attempt < 2) send(Frame(Frame.DATA, number, payload))
            }
            if (!acknowledged) throw IOException("No acknowledgement for part ${index + 1}")
            progress(index + 1, parts.size)
        }
    }

    /** The first frame for which pick gives a value, within the time; null: none came */
    fun <T> wait(ms: Long, pick: (Frame) -> T?): T? {
        val end = System.nanoTime() + ms * 1_000_000
        while (true) {
            val f = inbox.poll(end - System.nanoTime(), TimeUnit.NANOSECONDS) ?: return null
            if (f === END) { inbox.put(f); throw IOException("the band closed the link") }
            pick(f)?.let { return it }
            if (f.type != Frame.ACK) log("  other frame: type ${f.type}, ${f.data.size} B")
        }
    }

    override fun close() {
        if (::socket.isInitialized) runCatching { socket.close() }
    }

    companion object {
        val SPP: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
        private val END = Frame(Frame.NAK, 0, ByteArray(0)) // in the inbox: nothing more will come
    }
}
