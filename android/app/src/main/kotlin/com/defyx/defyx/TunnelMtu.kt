package de.unboundtech.defyxvpn

import android.Android

// The MTU of the tun: the size of the packets between Android and the core.
// Bigger packets mean fewer of them, so less CPU per byte. The core must use
// the same value, so it takes it first; if it can't, the tun keeps the size
// the core assumes on its own.
internal object TunnelMtu {
    private const val PREFERRED = 9000
    private const val CORE_DEFAULT = 1500

    fun agree(): Int =
            if (Android.setTunnelMTU(PREFERRED.toLong())) PREFERRED else CORE_DEFAULT
}
