package de.unboundtech.defyxvpn

import android.Android
import android.SocketProtector
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import android.os.SystemClock
import android.util.Log
import java.util.concurrent.CopyOnWriteArraySet
import kotlinx.coroutines.*
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

class DefyxVpnService : VpnService() {
    companion object {
        private const val TAG = "DefyxVpnService"
        private const val INSTANCE_TIMEOUT_MS = 5_000L
        private const val CORE_STOP_TIMEOUT_MS = 10_000L

        @Volatile private lateinit var instance: DefyxVpnService
        fun getInstance(): DefyxVpnService = instance

        // Completes with the instance the system is running. A stopped
        // service leaves `instance` pointing at a destroyed object, on which
        // startForeground does nothing.
        @Volatile private var running = CompletableDeferred<DefyxVpnService>()

        /** Starts the service if it is not running and returns the live instance. */
        suspend fun awaitRunning(context: Context): DefyxVpnService {
            context.startService(Intent(context, DefyxVpnService::class.java))
            return withTimeout(INSTANCE_TIMEOUT_MS) { running.await() }
        }

        // Starting and stopping the tunnel run one at a time, so a disconnect
        // during a connect cannot leave an interface that nothing reads.
        private val lifecycle = Mutex()
        private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
        @OptIn(ExperimentalCoroutinesApi::class)
        private val logDispatcher = Dispatchers.IO.limitedParallelism(1)

        private val tunnel = TunnelHandle<ParcelFileDescriptor>()
        @Volatile private var listener: ((String) -> Unit)? = null
        @Volatile private var isVpnConnected = false

        // Besides the activity's listener: the Quick Settings tile, while
        // the panel is open.
        private val statusObservers = CopyOnWriteArraySet<(String) -> Unit>()

        fun setVpnStatusListener(l: (String) -> Unit) {
            listener = l
        }
        fun clearVpnStatusListener(l: (String) -> Unit) {
            if (listener === l) listener = null
        }
        fun addStatusObserver(o: (String) -> Unit) {
            statusObservers.add(o)
        }
        fun removeStatusObserver(o: (String) -> Unit) {
            statusObservers.remove(o)
        }
        fun notifyVpnStatus(status: String) {
            listener?.invoke(status)
            statusObservers.forEach { it(status) }
        }

        fun isConnected(): Boolean = isVpnConnected
    }

    // How the user last had the tunnel opened, to open it so again.
    @Volatile private var split = SplitTunnel()

    private val notification by lazy { VpnNotification(this) }
    private val follower =
            ConnectionFollower(CoreMessages.connection, Host(), SystemClock::elapsedRealtime)

    private inner class Host : ConnectionHost {
        override val isTunnelUp
            get() = isVpnConnected
        override val hasApp
            get() = CoreMessages.hasApp
        override val isAppInFront
            get() = AppInFront.isTrue

        override fun startNextConfig(): Boolean {
            log("Next config asked for in the notification")
            return CoreMoves.start("nextConfig")
        }

        override fun reopenTunnel() {
            scope.launch {
                // Not once the user disconnected meanwhile.
                val stands = lifecycle.withLock { !isVpnConnected || openTunnel(split) }
                if (!stands) follower.ended()
            }
        }

        override fun disconnect() = stopVpn()

        override fun show(notice: Notice) = notification.show(notice)

        override fun showEnded(notice: Notice) = notification.showEnded(notice)
    }

    override fun onCreate() {
        super.onCreate()
        CrashReports.onProcessStart()
        instance = this
        AppProxy.install()
        NetworkWatch.start(this)
        notification.createChannel()
        CoreMessages.startService(follower)
        if (!running.complete(this)) {
            running = CompletableDeferred(this)
        }
    }

    override fun onDestroy() {
        running = CompletableDeferred()
        CoreMessages.stopService(follower)
        // The system destroys the service on revoke and when it is stopped.
        // The interface goes here; the core stops in the background because
        // it can take long and this runs on the main thread.
        if (tunnel.isOpen || isVpnConnected) {
            releaseTunnel()
            scope.launch { stopCore() }
            notifyVpnStatus("disconnected")
        }
        super.onDestroy()
        log("VPN Service Destroyed")
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            NoticeAction.DISCONNECT.intent -> stopVpn()
            // Off the main thread: the core can be busy.
            NoticeAction.NEXT_CONFIG.intent -> scope.launch { follower.nextConfig() }
        }
        return START_STICKY
    }

    // Returns whether the service became a foreground service. The type must
    // match the manifest; Android lists VPN apps under systemExempted.
    private fun startAsForeground(notice: Notice): Boolean =
            try {
                val built = notification.build(notice)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                    startForeground(
                            VpnNotification.ID,
                            built,
                            ServiceInfo.FOREGROUND_SERVICE_TYPE_SYSTEM_EXEMPTED
                    )
                } else {
                    startForeground(VpnNotification.ID, built)
                }
                true
            } catch (e: Exception) {
                CrashReports.recordNonFatal("startForeground", e)
                false
            }

    fun startVpn(split: SplitTunnel, onResult: (Boolean) -> Unit) {
        this.split = split
        scope.launch { onResult(lifecycle.withLock { openTunnel(split) }) }
    }

    // Answers true only once the interface exists and the tunnel reads it.
    private fun openTunnel(split: SplitTunnel): Boolean {
        Log.d(TAG, "startVpn called")
        var previous: ParcelFileDescriptor? = null
        try {
            notifyVpnStatus("connecting")
            // Opened again, the service is in the foreground already. Android
            // can refuse to put it there while the app is closed.
            val notice = follower.connecting()
            if (isVpnConnected) {
                notification.show(notice)
            } else if (!startAsForeground(notice)) {
                failTunnel()
                return false
            }
            logPrivateDns()

            val builder =
                    Builder()
                            .setSession("DefyxVPN")
                            .addAddress("172.18.0.1", 30)
                            .addAddress("fdfe:dcba:9876::1", 126)
                            .addRoute("0.0.0.0", 0)
                            .addRoute("::", 0)
                            .addDnsServer("172.18.0.2")
                            .setMtu(TunnelMtu.agree())
                            .setBlocking(false)

            SplitApps.apply(builder, this, split.mode, split.apps)

            val opened = builder.establish()
            previous = tunnel.replace(opened)

            val fd = opened?.fd ?: -1
            if (fd <= 0) {
                Log.e(TAG, "Failed to establish tun interface")
                failTunnel()
                return false
            }

            Android.setSocketProtector(
                    object : SocketProtector {
                        override fun protect(fileDescriptor: Int): Boolean =
                                this@DefyxVpnService.protect(fileDescriptor)
                    }
            )
            Android.setSplitTunnel(split.mode, split.rules, split.apps)
            if (!Android.startTunnel(fd.toLong())) {
                Log.e(TAG, "Tunnel start failed")
                failTunnel()
                return false
            }

            isVpnConnected = true
            AppProxy.setEnabled(true)
            notification.show(follower.connected())
            notifyVpnStatus("connected")
            return true
        } catch (e: Exception) {
            Log.e(TAG, "startVpn failed: ${e.message}", e)
            failTunnel()
            return false
        } finally {
            previous.closeQuietly()
        }
    }

    private fun failTunnel() {
        releaseTunnel()
        notification.show(Notice(NoticeText.FAILED.text))
        notifyVpnStatus("disconnected")
    }

    // An established interface that no tunnel reads from takes all traffic of
    // the device and drops it, so it is closed as soon as the tunnel fails.
    // The tunnel holds its own copy of the descriptor, so the interface only
    // goes away once both are closed. Safe to call when nothing is open.
    private fun releaseTunnel() {
        AppProxy.setEnabled(false)
        try {
            Android.stopTunnel()
        } catch (_: Exception) {}
        tunnel.close()
        isVpnConnected = false
    }

    // Stopping the core waits for its transports to shut down, which can take
    // long. It runs apart, so a stuck core cannot hold up the disconnect.
    private suspend fun stopCore(): Boolean {
        val stopping = scope.async {
            try {
                Android.stopVPN()
                true
            } catch (e: Exception) {
                log("Error stopping VPN: ${e.message}")
                false
            }
        }
        val stopped = withTimeoutOrNull(CORE_STOP_TIMEOUT_MS) { stopping.await() }
        if (stopped == null) {
            log("Core still stopping after ${CORE_STOP_TIMEOUT_MS / 1000}s, not waiting for it")
        }
        return stopped == true
    }

    // A Private DNS hostname makes Android send all DNS to that server through
    // the VPN. Servers that only accept local addresses then fail, so the
    // setting is logged to explain such reports.
    private fun logPrivateDns() {
        val server = PrivateDns.host(this) ?: return
        log("Private DNS is set to $server, DNS of other apps goes to it through the VPN")
    }

    /**
     * Closes the tunnel, then stops the core. [onDone] runs once the
     * interface is gone and the core has stopped or [CORE_STOP_TIMEOUT_MS]
     * passed, with whether the core stopped in time.
     */
    fun stopVpn(onDone: (Boolean) -> Unit = {}) {
        scope.launch {
            val stopped =
                    lifecycle.withLock {
                        notifyVpnStatus("disconnecting")
                        // The interface goes first: it carries the device's
                        // traffic and closes at once.
                        releaseTunnel()
                        val coreStopped = stopCore()
                        withContext(Dispatchers.Main) {
                            stopForeground(STOP_FOREGROUND_REMOVE)
                            notification.clear()
                            // The next connect starts it again, see awaitRunning.
                            stopSelf()
                        }
                        notifyVpnStatus("disconnected")
                        coreStopped
                    }
            onDone(stopped)
        }
    }

    fun measurePing(): Long {
        return try {
            Android.measurePing()
        } catch (e: Exception) {
            log("Measure Ping failed: ${e.message}")
            0
        }
    }

    fun connectVPN(
            cacheDir: String,
            flowLine: String,
            pattern: String,
            deepScan: Boolean
    ) {
        scope.launch {
            try {
                // The last argument, healthCheck, is ignored by the core, which never
                // reconnects on its own.
                Android.startVPN(cacheDir, flowLine, pattern, deepScan, false)
            } catch (e: Exception) {
                log("Start VPN failed: ${e.message}")
            }
        }
    }
    fun disconnectVPN() {
        try {
            Android.stopVPN()
        } catch (e: Exception) {
            log("Stop VPN failed: ${e.message}")
        }
    }

    fun getFlag(): String {
        return try {
            Android.getFlag()
        } catch (e: Exception) {
            log("Get Flag failed: ${e.message}")
            ""
        }
    }

    fun setAsnName() {
        try {
            Android.setAsnName()
        } catch (e: Exception) {
            log("Set ASN Name failed: ${e.message}")
        }
    }

    fun getFlowLine(isTest: Boolean, token: String): String {
        return try {
            Android.getFlowLine(isTest, token)
        } catch (e: Exception) {
            log("Get Flow Line failed: ${e.message}")
            ""
        }
    }

    fun getCachedFlowLine(): String {
        return try {
            Android.getCachedFlowLine()
        } catch (e: Exception) {
            log("Get Cached Flow Line failed: ${e.message}")
            ""
        }
    }

    fun decodeAndVerifyFlowline(flowLine: String): String {
        return try {
            Android.decodeAndVerifyFlowline(flowLine)
        } catch (e: Exception) {
            log("Decode and Verify Flowline failed: ${e.message}")
            ""
        }
    }

    // Into the core's log, off the calling thread: Android.log waits for
    // the core's logger, which can be held while the core is busy (stopping,
    // for one). onDestroy called it on the main thread: ANR. One at a time,
    // so the lines keep their order.
    fun log(message: String) {
        scope.launch(logDispatcher) {
            try {
                Android.log(message)
            } catch (e: Exception) {
                Log.e(TAG, "Core log failed: ${e.message}", e)
            }
        }
    }

    fun getVpnStatus(): String = if (isVpnConnected) "connected" else "disconnected"

    fun isTunnelRunning(): Boolean = isVpnConnected

    override fun onTaskRemoved(rootIntent: Intent?) {
        super.onTaskRemoved(rootIntent)
        Log.d(TAG, "Task removed")
    }

    override fun onRevoke() {
        super.onRevoke()
        Log.d("VPN_SERVICE", "Revoked")
        stopVpn()
    }

    fun login(email: String, password: String, device: String): String {
        return try {
            Android.login(email, password, device)
        } catch (e: Exception) {
            log("Login failed: ${e.message}")
            ""
        }
    }

    fun loginByCode(code: String, device: String): String {
        return try {
            Android.loginByCode(code, device)
        } catch (e: Exception) {
            log("Login by code failed: ${e.message}")
            ""
        }
    }
}
