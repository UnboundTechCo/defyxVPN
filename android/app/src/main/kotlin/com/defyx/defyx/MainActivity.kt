package de.unboundtech.defyxvpn

import android.Android
import android.Manifest
import android.ProgressListener
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.net.VpnService
import android.os.BatteryManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.view.WindowCompat
import androidx.lifecycle.lifecycleScope
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin
import java.io.ByteArrayOutputStream
import java.io.File
import java.net.*
import java.security.MessageDigest
import java.util.concurrent.ConcurrentLinkedQueue
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import kotlinx.coroutines.*
import kotlinx.coroutines.sync.Semaphore
import kotlinx.coroutines.sync.withPermit

private const val VPN_REQUEST_CODE = 1000
private const val TAG = "MainActivity"
private const val APP_ICON_SIZE_PX = 96

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.defyx.vpn"
    private val STATUS_CHANNEL = "com.defyx.vpn_events"
    private val VIBRATION_CHANNEL = "com.defyx.vibration"
    private val BATTERY_CHANNEL = "com.defyx.battery"
    private var eventSink: EventChannel.EventSink? = null
    private var pendingVpnResult: MethodChannel.Result? = null
    private var pendingConnectArgs: Map<String, Any>? = null
    private var pendingTileAction: String? = null
    private var vpnServiceStarted = false
    private val NOTIFICATION_PERMISSION_REQUEST_CODE = 1010
    private lateinit var vibrationPlugin: VibrationPlugin
    private val iconPermits = Semaphore(2)

    // Tells Flutter when the tunnel goes down outside the app's own
    // disconnect: from the notification, on revoke, or when it fails.
    private val vpnStatusListener: (String) -> Unit = { status ->
        runOnUiThread { sendVpnStatusToFlutter(status) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // The AdMob native card on the main screen.
        GoogleMobileAdsPlugin.registerNativeAdFactory(
                flutterEngine,
                DefyxNativeAdFactory.FACTORY_ID,
                DefyxNativeAdFactory(this),
        )

        DefyxVpnService.setVpnStatusListener(vpnStatusListener)
        vibrationPlugin = VibrationPlugin(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
                call,
                result ->
            lifecycleScope.launch { handleMethodCall(call, MainThreadResult(result)) }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, STATUS_CHANNEL)
                .setStreamHandler(
                        object : EventChannel.StreamHandler {
                            override fun onListen(
                                    arguments: Any?,
                                    events: EventChannel.EventSink?
                            ) {
                                eventSink = events
                                // sendVpnStatusToFlutter("disconnected")
                            }
                            override fun onCancel(arguments: Any?) {
                                eventSink = null
                            }
                        }
                )

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "com.defyx.progress_events")
                .setStreamHandler(ProgressStreamHandler())

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "com.defyx.crash_events")
                .setStreamHandler(CrashStreamHandler())
        
        // The battery level for AnimationService, off the main thread:
        // BatteryManager asks a system service over binder, which can block
        // for seconds (battery_plus ran it on the main thread: ANR).
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(
                        messenger,
                        BATTERY_CHANNEL,
                        StandardMethodCodec.INSTANCE,
                        messenger.makeBackgroundTaskQueue()
                )
                .setMethodCallHandler { call, result ->
                    if (call.method != "level") {
                        result.notImplemented()
                        return@setMethodCallHandler
                    }
                    val level =
                            try {
                                (getSystemService(Context.BATTERY_SERVICE) as BatteryManager)
                                        .getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
                            } catch (e: Exception) {
                                -1
                            }
                    result.success(if (level in 0..100) level else -1)
                }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VIBRATION_CHANNEL).setMethodCallHandler {
                call, result ->
            vibrationPlugin.handleMethodCall(call, result)
        }
    }
    /**
     * SHA-256 fingerprints ("AA:BB:...") of the certificates this install is
     * signed with, past ones included after a key rotation. For AppIntegrity
     * (Dart), which tells our builds from repackaged copies.
     */
    private fun signingCertificates(): List<String> {
        val signatures =
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        val info =
                                packageManager
                                        .getPackageInfo(
                                                packageName,
                                                PackageManager.GET_SIGNING_CERTIFICATES
                                        )
                                        .signingInfo
                        when {
                            info == null -> null
                            info.hasMultipleSigners() -> info.apkContentsSigners
                            else -> info.signingCertificateHistory
                        }
                    } else {
                        @Suppress("DEPRECATION")
                        packageManager
                                .getPackageInfo(packageName, PackageManager.GET_SIGNATURES)
                                .signatures
                    }
                } catch (e: Exception) {
                    null
                }
        return signatures.orEmpty().map { signature ->
            MessageDigest.getInstance("SHA-256").digest(signature.toByteArray()).joinToString(
                    ":"
            ) { "%02X".format(it) }
        }
    }

    private fun grantNotificationPermission() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
                        PackageManager.PERMISSION_GRANTED
        ) return
        // Some ROMs (seen on Huawei) have no permission screen to start.
        try {
            ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    NOTIFICATION_PERMISSION_REQUEST_CODE
            )
        } catch (e: ActivityNotFoundException) {
            CrashReports.recordNonFatal("notification permission request", e)
        }
    }

    // Aggressive OEM battery managers (MIUI, Huawei, ColorOS, etc.) can kill the app in the
    // background without this exemption; only prompt once so we don't nag on every launch.
    private fun requestIgnoreBatteryOptimizations() {
        val prefs = getSharedPreferences("defyx_prefs", Context.MODE_PRIVATE)
        if (prefs.getBoolean("battery_optimization_requested", false)) return

        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        if (powerManager.isIgnoringBatteryOptimizations(packageName)) return

        try {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
            intent.data = Uri.parse("package:$packageName")
            startActivity(intent)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to request battery optimization exemption", e)
        } finally {
            prefs.edit().putBoolean("battery_optimization_requested", true).apply()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        CrashReports.onProcessStart()

        // A restored activity gets its old intent again: that tap was handled.
        if (savedInstanceState == null) takeTileAction(intent)
        grantNotificationPermission()
        requestIgnoreBatteryOptimizations()
        startVpnService()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        takeTileAction(intent)
    }

    // A tap on the Quick Settings tile, kept for Flutter to pick up
    // (takeTileAction) once it is in front. Not from recents, which repeat
    // the intent the task started with.
    private fun takeTileAction(intent: Intent?) {
        if (intent == null) return
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        pendingTileAction = intent.getStringExtra(VpnTileService.EXTRA_ACTION) ?: return
        intent.removeExtra(VpnTileService.EXTRA_ACTION)
    }

    override fun onResume() {
        super.onResume()
        if (!vpnServiceStarted) startVpnService()
    }

    override fun onPostResume() {
        super.onPostResume()

        // Android 15+ already enforces edge-to-edge for our target. On older
        // versions, configure the bars after Flutter restores its window flags.
        if (Build.VERSION.SDK_INT in Build.VERSION_CODES.O until Build.VERSION_CODES.VANILLA_ICE_CREAM) {
            WindowCompat.enableEdgeToEdge(window)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                window.isNavigationBarContrastEnforced = true
            }
        }
    }

    // Android refuses to start a service while the app counts as in the
    // background, which it can still be in onCreate (an activity created
    // behind the lock screen, for one). Tried again once it is in front.
    private fun startVpnService() {
        vpnServiceStarted =
                try {
                    startService(Intent(this, DefyxVpnService::class.java))
                    true
                } catch (e: IllegalStateException) {
                    CrashReports.recordNonFatal("VPN service start in onCreate", e)
                    false
                }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(
                flutterEngine,
                DefyxNativeAdFactory.FACTORY_ID,
        )
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onDestroy() {
        DefyxVpnService.clearVpnStatusListener(vpnStatusListener)
        super.onDestroy()
    }

    private suspend fun handleMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "connect" -> connectVpn(call.arguments as? Map<String, Any>, result)
                "disconnect" -> disconnectVpn(result)
                "isVPNPrepared" -> result.success(true)
                "prepareVPN" -> grantVpnPermission(result)
                "getVpnStatus" -> getVpnStatus(result)
                // Back on the main screen: leave the app in the background
                // instead of finishing the activity, so the Flutter side (and
                // an ad on screen) survives and reopening comes straight back.
                "moveToBackground" -> result.success(moveTaskToBack(true))
                "isTunnelRunning" -> isTunnelRunning(result)
                "calculatePing" -> calculatePing(result)
                "getFlag" -> getFlag(result)
                "startVPN" -> startVPN(call.arguments as? Map<String, Any>, result)
                "stopVPN" -> stopVPN(result)
                "nextStep" -> nextStep(result)
                "getInstalledApps" -> getInstalledApps(result)
                "getAppIcon" -> getAppIcon(call.argument<String>("packageName"), result)
                "grantVpnPermission" -> grantVpnPermission(result)
                "setAsnName" -> setAsnName(result)
                "setTimezone" -> setTimezone(call.arguments as? Map<String, Any>, result)
                "getFlowLine" -> getFlowLine(call.arguments as? Map<String, Any>, result)
                "getCachedFlowLine" -> getCachedFlowLine(result)
                "decodeAndVerifyFlowline" -> decodeAndVerifyFlowline(call.arguments as? Map<String, Any>, result)
                "setCacheDir" -> setCacheDir(call.arguments as? Map<String, Any>, result)
                "getSharedDirectory" -> result.success("${cacheDir.absolutePath}/defyx")
                "setConnectionMethod" ->
                        setConnectionMethod(call.arguments as? Map<String, Any>, result)
                "login" -> login(call.arguments as? Map<String, Any>, result)
                "loginByCode" -> loginByCode(call.arguments as? Map<String, Any>, result)
                "getPrivateDnsHost" -> result.success(PrivateDns.host(this) ?: "")
                "getSigningCertificates" -> {
                    // A binder call: off the main thread.
                    val certificates = withContext(Dispatchers.IO) { signingCertificates() }
                    result.success(certificates)
                }
                "openNetworkSettings" -> result.success(PrivateDns.openSettings(this))
                "takeTileAction" -> {
                    result.success(pendingTileAction)
                    pendingTileAction = null
                }
                "setTilePremium" -> {
                    VpnTileService.setPremium(this, call.argument<Boolean>("premium") == true)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error handling method call: ${call.method}", e)
            result.error("METHOD_ERROR", "Error executing ${call.method}", e.message)
        }
    }

    private suspend fun prepareVpn(result: MethodChannel.Result) {
        val vpnIntent = VpnService.prepare(this)
        if (vpnIntent != null) {
            result.success(true)
        } else {
            result.success(false)
        }
    }
    private fun connectVpn(args: Map<String, Any>?, result: MethodChannel.Result) {
        val vpnIntent = VpnService.prepare(this)
        if (vpnIntent != null) {
            pendingVpnResult = result
            pendingConnectArgs = args ?: emptyMap()
            try {
                startActivityForResult(vpnIntent, VPN_REQUEST_CODE)
            } catch (e: Exception) {
                pendingVpnResult = null
                pendingConnectArgs = null
                result.error("VPN_PERMISSION_ERROR", "Failed to request VPN permission", e.message)
            }
        } else {
            startTunnel(args, result)
        }
    }

    // Answers with whether the tunnel really started, so a failure shows as
    // one instead of a connection that carries no traffic. The service may
    // have stopped since the last disconnect, so it is started first.
    private fun startTunnel(args: Map<String, Any>?, result: MethodChannel.Result) {
        lifecycleScope.launch {
            val service =
                    try {
                        DefyxVpnService.awaitRunning(this@MainActivity)
                    } catch (e: Exception) {
                        Log.e(TAG, "VPN service did not start", e)
                        result.success(false)
                        return@launch
                    }
            service.startVpn(
                    this@MainActivity,
                    args?.get("mode") as? String ?: "off",
                    args?.get("rules") as? String ?: "[]",
                    args?.get("apps") as? String ?: "[]"
            ) { started -> result.success(started) }
        }
    }

    private fun grantVpnPermission(result: MethodChannel.Result) {
        try {
            val vpnIntent = VpnService.prepare(this)
            if (vpnIntent != null) {
                pendingVpnResult = result
                pendingConnectArgs = null
                startActivityForResult(vpnIntent, VPN_REQUEST_CODE)
            } else {
                result.success(true)
            }
        } catch (e: SecurityException) {
            Log.e(TAG, "SecurityException requesting VPN permission", e)
            // Answered here; a dialog result that still comes must not
            // answer it again.
            if (pendingVpnResult === result) pendingVpnResult = null
            result.error("VPN_PERMISSION_DENIED", "VPN permission denied", e.message)
        } catch (e: Exception) {
            Log.e(TAG, "Exception requesting VPN permission", e)
            if (pendingVpnResult === result) pendingVpnResult = null
            result.error("VPN_PERMISSION_ERROR", "Failed to request VPN permission", e.message)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == VPN_REQUEST_CODE) {
            val res = pendingVpnResult ?: return
            val connectArgs = pendingConnectArgs
            pendingVpnResult = null
            pendingConnectArgs = null

            if (resultCode != Activity.RESULT_OK) {
                res.success(false)
            } else if (connectArgs != null) {
                startTunnel(connectArgs, res)
            } else {
                res.success(true)
            }
        }
    }

    // Answers once the interface is gone and the core has stopped, so the
    // app never shows disconnected while the tunnel still exists.
    private fun disconnectVpn(result: MethodChannel.Result) =
            try {
                DefyxVpnService.getInstance().stopVpn { coreStopped ->
                    result.success(coreStopped)
                }
            } catch (e: Exception) {
                result.error("VPN_STOP_ERROR", "Failed to stop VPN", e.message)
            }

    private fun getVpnStatus(result: MethodChannel.Result) =
            try {
                result.success(DefyxVpnService.getInstance().getVpnStatus())
            } catch (e: Exception) {
                result.error("GET_STATUS_ERROR", "Failed to get VPN status", e.message)
            }
    private fun isTunnelRunning(result: MethodChannel.Result) =
            try {
                result.success(DefyxVpnService.getInstance().isTunnelRunning())
            } catch (e: Exception) {
                result.error("GET_STATUS_ERROR", "Failed to get tunnel status", e.message)
            }

    private fun sendVpnStatusToFlutter(status: String) {
        eventSink?.success(mapOf("status" to status))
    }

    private fun calculatePing(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val ping = DefyxVpnService.getInstance().measurePing()
                result.success(ping)
            } catch (e: Exception) {
                Log.e("Ping", "Ping failed: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error("PING_ERROR", "Failed to calculate ping", e.localizedMessage)
                }
            }
        }
    }

    private fun startVPN(args: Map<String, Any>?, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val flowLine = args?.get("flowLine") as? String
                val pattern = args?.get("pattern") as? String
                val deepScan = args?.get("deepScan") as? String
                val healthCheck = args?.get("healthCheck") as? String
                val boolDeepScan = deepScan.toBoolean()
                val boolHealthCheck = healthCheck.toBoolean()
                if (flowLine.isNullOrEmpty() || pattern.isNullOrEmpty()) {
                    withContext(Dispatchers.Main) {
                        result.error(
                                "INVALID_ARGUMENT",
                                "flowLine or pattern is missing or empty",
                                null
                        )
                    }
                    return@launch
                }
                val vpnCacheDir = "${cacheDir.absolutePath}/defyx"
                val cacheDirectory = File(vpnCacheDir)
                if (!cacheDirectory.exists()) {
                    cacheDirectory.mkdirs()
                }
                DefyxVpnService.getInstance()
                        .connectVPN(vpnCacheDir, flowLine, pattern, boolDeepScan, boolHealthCheck)
                result.success(true)
            } catch (e: Exception) {
                Log.e("Start VPN", "Start VPN failed: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error("PING_ERROR", "Failed to Start VPN", e.localizedMessage)
                }
            }
        }
    }

    private fun stopVPN(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                DefyxVpnService.getInstance().disconnectVPN()
                result.success(true)
            } catch (e: Exception) {
                Log.e("Stop VPN", "Stop VPN failed: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error("PING_ERROR", "Failed to Stop VPN", e.localizedMessage)
                }
            }
        }
    }

    private fun nextStep(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            val switched = DefyxVpnService.getInstance().nextStep()
            withContext(Dispatchers.Main) { result.success(switched) }
        }
    }

    private fun getInstalledApps(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val apps =
                        listOf(Intent.CATEGORY_LAUNCHER, Intent.CATEGORY_LEANBACK_LAUNCHER)
                                .flatMap { category ->
                                    packageManager.queryIntentActivities(
                                            Intent(Intent.ACTION_MAIN).addCategory(category),
                                            PackageManager.MATCH_ALL
                                    )
                                }
                                .map { it.activityInfo.applicationInfo }
                                .filter { it.packageName != packageName }
                                .distinctBy { it.packageName }
                                .mapNotNull { appEntry(it) }
                withContext(Dispatchers.Main) { result.success(apps) }
            } catch (e: Exception) {
                Log.e(TAG, "Get installed apps failed: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error("GET_APPS_ERROR", "Failed to list apps", e.localizedMessage)
                }
            }
        }
    }

    private fun appEntry(info: ApplicationInfo): Map<String, Any?>? {
        val name = runCatching { info.loadLabel(packageManager).toString() }.getOrNull() ?: return null
        return mapOf("name" to name, "packageName" to info.packageName)
    }

    private fun getAppIcon(packageName: String?, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            val icon =
                    iconPermits.withPermit {
                        packageName?.let {
                            runCatching {
                                        drawableToPng(
                                                packageManager.getApplicationIcon(it),
                                                APP_ICON_SIZE_PX
                                        )
                                    }
                                    .getOrNull()
                        }
                    }
            withContext(Dispatchers.Main) { result.success(icon) }
        }
    }

    private fun drawableToPng(drawable: Drawable, sizePx: Int): ByteArray {
        val bitmap =
                if (drawable is BitmapDrawable && drawable.bitmap.width == sizePx) {
                    drawable.bitmap
                } else {
                    Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888).also {
                        val canvas = Canvas(it)
                        drawable.setBounds(0, 0, canvas.width, canvas.height)
                        drawable.draw(canvas)
                    }
                }
        return ByteArrayOutputStream().use { stream ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
            stream.toByteArray()
        }
    }

    private fun getFlag(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val flag = DefyxVpnService.getInstance().getFlag()
                result.success(flag)
            } catch (e: Exception) {
                e.printStackTrace()
                withContext(Dispatchers.Main) { result.success("xx") }
            }
        }
    }
    private fun setAsnName(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                DefyxVpnService.getInstance().setAsnName()
                result.success("success")
            } catch (e: Exception) {
                e.printStackTrace()
                withContext(Dispatchers.Main) { result.success("failed") }
            }
        }
    }
    private fun setTimezone(args: Map<String, Any>?, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val timezone = args?.get("timezone") as? String
                if (timezone.isNullOrEmpty()) {
                    withContext(Dispatchers.Main) {
                        result.error("INVALID_ARGUMENT", "timezone is missing or empty", null)
                    }
                    return@launch
                }
                // Straight to the core: the service may not be created yet
                // this early (its instance is then uninitialized).
                Android.setTimeZone(timezone.toFloat())
                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                CrashReports.recordNonFatal("setTimezone", e)
                withContext(Dispatchers.Main) {
                    result.error("PING_ERROR", "Failed to Set Local Timezone", e.localizedMessage)
                }
            }
        }
    }
    private fun getFlowLine(args: Map<String, Any>?, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val isTest = args?.get("isTest") as? String
                val token = args?.get("token") as String
                if (isTest.isNullOrEmpty()) {
                    withContext(Dispatchers.Main) {
                        result.error("INVALID_ARGUMENT", "isTest is missing or empty", null)
                    }
                    return@launch
                }
                val isTestBoolean = isTest.toBoolean()
                val flowLine = DefyxVpnService.getInstance().getFlowLine(isTestBoolean,token)
                result.success(flowLine)
            } catch (e: Exception) {
                Log.e("Get Flow Line", "Get Flow Line failed: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error(
                            "GET_FLOW_LINE_ERROR",
                            "Failed to Get Flow Line",
                            e.localizedMessage
                    )
                }
            }
        }
    }

    private fun getCachedFlowLine(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val flowLine = DefyxVpnService.getInstance().getCachedFlowLine()
                result.success(flowLine)
            } catch (e: Exception) {
                Log.e("Get Cached Flow Line", "Get Cached Flow Line failed: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error(
                            "GET_CACHED_FLOW_LINE_ERROR",
                            "Failed to Get Cached Flow Line",
                            e.localizedMessage
                    )
                }
            }
        }
    }

    private fun decodeAndVerifyFlowline(args: Map<String, Any>?, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val flowLine = args?.get("flowLine") as? String
                if (flowLine.isNullOrEmpty()) {
                    withContext(Dispatchers.Main) {
                        result.error("INVALID_ARGUMENT", "flowLine is missing or empty", null)
                    }
                    return@launch
                }
                val decodedFlowLine = DefyxVpnService.getInstance().decodeAndVerifyFlowline(flowLine)
                result.success(decodedFlowLine)
            } catch (e: Exception) {
                Log.e("Decode And Verify Flowline", "Decode And Verify Flowline failed: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error(
                            "DECODE_VERIFY_FLOWLINE_ERROR",
                            "Failed to decode and verify flowline",
                            e.localizedMessage
                    )
                }
            }
        }
    }

    private fun setConnectionMethod(args: Map<String, Any>?, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val method = args?.get("method") as? String
                if (method.isNullOrEmpty()) {
                    withContext(Dispatchers.Main) {
                        result.error("INVALID_ARGUMENT", "method is missing or empty", null)
                    }
                    return@launch
                }
                DefyxVpnService.getInstance().setConnectionMethod(method)
                result.success(true)
            } catch (e: Exception) {
                Log.e("Set Connection Method", "Set Connection Method failed: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error(
                            "PING_ERROR",
                            "Failed to Set Connection Method",
                            e.localizedMessage
                    )
                }
            }
        }
    }

    private fun setCacheDir(args: Map<String, Any>?, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val cacheDir = args?.get("cacheDir") as? String
                if (cacheDir.isNullOrEmpty()) {
                    withContext(Dispatchers.Main) {
                        result.error("INVALID_ARGUMENT", "cacheDir is missing or empty", null)
                    }
                    return@launch
                }
                // Straight to the core, like setTimezone: called at start-up,
                // before the service exists. The core also points Go's crash
                // output here, and moves the last run's aside for main.dart
                // to report.
                File(cacheDir).mkdirs()
                Android.setCacheDir(cacheDir)
                withContext(Dispatchers.Main) { result.success(true) }
            } catch (e: Exception) {
                CrashReports.recordNonFatal("setCacheDir", e)
                withContext(Dispatchers.Main) {
                    result.error(
                            "SET_CACHE_DIR_ERROR",
                            "Failed to Set Cache Dir",
                            e.localizedMessage
                    )
                }
            }
        }
    }

    private fun login(args: Map<String, Any>?, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val email = args?.get("email") as? String
                val password = args?.get("password") as? String
                if (email.isNullOrEmpty() || password.isNullOrEmpty()) {
                    withContext(Dispatchers.Main) {
                        result.error(
                                "INVALID_ARGUMENT",
                                "email or password is missing or empty",
                                null
                        )
                    }
                    return@launch
                }
                val device = args?.get("device") as? String ?: ""
                val loginResult = DefyxVpnService.getInstance().login(email, password, device)
                result.success(loginResult)
            } catch (e: Exception) {
                Log.e("Login", "Login failed: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error("LOGIN_ERROR", "Failed to login", e.localizedMessage)
                }
            }
        }
    }

    private fun loginByCode(args: Map<String, Any>?, result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val code = args?.get("code") as? String
                if (code.isNullOrEmpty()) {
                    withContext(Dispatchers.Main) {
                        result.error(
                                "INVALID_ARGUMENT",
                                "code is missing or empty",
                                null
                        )
                    }
                    return@launch
                }
                val device = args?.get("device") as? String ?: ""
                val loginResult = DefyxVpnService.getInstance().loginByCode(code, device)
                result.success(loginResult)
            } catch (e: Exception) {
                Log.e("Login by code", "Login failed: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error("LOGIN_ERROR", "Failed to login by code", e.localizedMessage)
                }
            }
        }
    }
}

/**
 * Replies to Flutter on the main thread, where the embedding expects them,
 * whichever thread the handler finished on. Several handlers finish on
 * Dispatchers.IO.
 *
 * Only the first reply goes through. Flutter throws on a second one, and a
 * VPN permission answered twice crashed the app that way (Crashlytics:
 * "Reply already submitted" from onActivityResult, on a Xiaomi TV).
 */
private class MainThreadResult(private val result: MethodChannel.Result) : MethodChannel.Result {
    // Read and written on the main thread only.
    private var replied = false

    private fun reply(block: () -> Unit) {
        val once: () -> Unit = {
            if (replied) {
                Log.w(TAG, "A method call was answered twice; the second answer is dropped")
            } else {
                replied = true
                block()
            }
        }
        if (Looper.myLooper() == Looper.getMainLooper()) {
            once()
        } else {
            mainHandler.post(once)
        }
    }

    override fun success(value: Any?) = reply { result.success(value) }

    override fun error(code: String, message: String?, details: Any?) =
            reply { result.error(code, message, details) }

    override fun notImplemented() = reply { result.notImplemented() }

    private companion object {
        val mainHandler = Handler(Looper.getMainLooper())
    }
}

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
class ProgressStreamHandler : EventChannel.StreamHandler, ProgressListener {

    @Volatile private var eventSink: EventChannel.EventSink? = null

    private val queue = ConcurrentLinkedQueue<String>()
    private val pending = AtomicInteger()
    private val dropped = AtomicInteger()
    private val scheduled = AtomicBoolean(false)
    private val main = Handler(Looper.getMainLooper())

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        this.eventSink = events
        Android.setProgressListener(this)
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }

    override fun onProgress(msg: String?) {
        val message = msg ?: return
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

        /** Messages the app acts on (see _handleVPNUpdates in vpn.dart). */
        fun isState(message: String) =
                message.startsWith("Data: ") || message.contains("VPN Service Destroyed")
    }
}

class CrashStreamHandler : EventChannel.StreamHandler {

    // CrashReports records recovered Go panics for the whole process; this
    // only shows them in the app's log while a UI listens.
    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        CrashReports.panicForwarder = { crash ->
            CoroutineScope(Dispatchers.Main).launch { events?.success(crash) }
        }
    }

    override fun onCancel(arguments: Any?) {
        CrashReports.panicForwarder = null
    }
}
