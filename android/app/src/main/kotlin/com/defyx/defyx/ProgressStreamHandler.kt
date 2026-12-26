package de.unboundtech.defyxvpn

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import java.util.concurrent.ConcurrentLinkedQueue
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger

/**
 * The core's progress messages to Dart: state ("Data: VPN connected", ...)
 * and a log line for nearly everything it does.
 *
 * Each message used to wait as its own main-thread task. A busy core logs
 * faster than the main thread delivers, so the backlog grew until the main
 * thread stalled (ANR in EventSink.success) or the heap ran out (OOM in
 * onProgress). Messages now queue here and go out in batches, a few per
 * main-loop turn. Past [MAX_PENDING], plain log lines are dropped and
 * counted; state messages, which the app acts on, never are.
 */
internal class ProgressStreamHandler : EventChannel.StreamHandler, CoreMessageListener {

    @Volatile private var eventSink: EventChannel.EventSink? = null

    private val queue = ConcurrentLinkedQueue<String>()
    private val pending = AtomicInteger()
    private val dropped = AtomicInteger()
    private val scheduled = AtomicBoolean(false)
    private val main = Handler(Looper.getMainLooper())

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        this.eventSink = events
        CoreMessages.openApp(this)
        // The core said so before this app was there, and may not again soon.
        val quality = CoreMessages.connection.quality
        if (quality.isBad) take(quality.message)
    }

    override fun onCancel(arguments: Any?) {
        CoreMessages.closeApp(this)
        this.eventSink = null
    }

    override fun take(message: String) {
        if (!isState(message) && pending.get() >= MAX_PENDING) {
            dropped.incrementAndGet()
            return
        }
        queue.add(message)
        pending.incrementAndGet()
        if (scheduled.compareAndSet(false, true)) main.post(drain)
    }

    private val drain =
            object : Runnable {
                override fun run() {
                    // Without a UI (the service runs on) they are let go.
                    val sink = eventSink
                    val skipped = dropped.getAndSet(0)
                    if (skipped > 0) {
                        sink?.success("[$skipped log lines dropped: the core logged faster than the app could take them]")
                    }
                    var sent = 0
                    while (sent < BATCH) {
                        val message = queue.poll() ?: break
                        pending.decrementAndGet()
                        sink?.success(message)
                        sent++
                    }
                    if (queue.isNotEmpty()) {
                        main.post(this) // The rest next turn, after other work.
                        return
                    }
                    scheduled.set(false)
                    // A message added after the last poll saw `scheduled` set.
                    if (queue.isNotEmpty() && scheduled.compareAndSet(false, true)) {
                        main.post(this)
                    }
                }
            }

    companion object {
        private const val MAX_PENDING = 2000
        private const val BATCH = 100

        /** Messages the app acts on (see VpnEventHandler in Dart). */
        fun isState(message: String) =
                message.startsWith("Data: ") || message.contains("VPN Service Destroyed")
    }
}
