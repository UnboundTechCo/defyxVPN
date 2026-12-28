package de.unboundtech.defyxvpn

import android.Android
import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Build
import android.util.Log
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/**
 * Tells the core when the device moves to another network, so it lets go of
 * the connections the old one carried and doesn't count them as cut. Only the
 * kind of link is passed, by the names DeviceState (Dart) uses at a connect:
 * "wifi", "ethernet", "cellular", "" for any other kind, or "none" without a
 * network.
 *
 * It watches the best network that is no VPN. The app's default network would
 * be the wrong one: to an app that runs a VPN, Android names this VPN as the
 * default, even when the VPN leaves the app out, and it stays the same
 * whatever happens under it.
 */
internal object NetworkWatch {
    private const val TAG = "NetworkWatch"

    // One change at a time, so they reach the core in order, and off the
    // system's callback thread: the core can be busy starting or stopping.
    @OptIn(ExperimentalCoroutinesApi::class)
    private val inOrder: CoroutineDispatcher = Dispatchers.IO.limitedParallelism(1)
    private val scope = CoroutineScope(SupervisorJob() + inOrder)

    private var watching = false

    /** Starts watching, once per process. Safe to call again. */
    @Synchronized
    fun start(context: Context) {
        if (watching) return
        val connectivity =
                context.applicationContext.getSystemService(ConnectivityManager::class.java)
                        ?: return
        // Android asks for the same network itself, so this brings up none
        // that isn't up already.
        val underVpn =
                NetworkRequest.Builder()
                        .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                        .addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
                        .build()
        try {
            connectivity.requestNetwork(underVpn, Changes(connectivity))
            watching = true
        } catch (e: RuntimeException) {
            // Some Android 11 devices refuse with a SecurityException. The core
            // then learns of a change at the next connect, as before.
            CrashReports.recordNonFatal("requestNetwork", e)
        }
    }

    // Called on one thread.
    private class Changes(private val connectivity: ConnectivityManager) :
            ConnectivityManager.NetworkCallback() {
        private val moves = NetworkMoves<Network>(offline = connectivity.activeNetwork == null)

        override fun onAvailable(network: Network) {
            // From Android 8 on, onCapabilitiesChanged always follows.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) return
            connectivity.getNetworkCapabilities(network)?.let { onCapabilitiesChanged(network, it) }
        }

        override fun onCapabilitiesChanged(network: Network, capabilities: NetworkCapabilities) {
            if (moves.on(network)) tellCore(kindOf(capabilities))
        }

        override fun onLost(network: Network) {
            if (moves.lost(network)) tellCore("none")
        }
    }

    private fun kindOf(capabilities: NetworkCapabilities): String =
            when {
                capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
                capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
                capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "cellular"
                else -> ""
            }

    private fun tellCore(link: String) {
        scope.launch {
            try {
                Android.networkChanged(link)
            } catch (e: Exception) {
                Log.w(TAG, "The core did not take the network change", e)
            }
        }
    }
}
