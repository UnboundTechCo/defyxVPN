package de.unboundtech.defyxvpn

/**
 * What the core's messages tell of the connection in use: how good it is,
 * the method it runs through, and whether there is another config to move
 * to. Flutter keeps the same from the same messages; this is for while there
 * is no Flutter, and for telling it once it is back.
 */
internal class CurrentConnection {
    @Volatile
    var quality = ConnectionQuality.UNKNOWN
        private set

    @Volatile
    var method = ""
        private set

    // As the core last said, 0 for not known: the steps of all groups, and
    // the configs of the step in use.
    @Volatile private var steps = 0
    @Volatile private var configs = 0

    /** Whether there is another config to move to, as configNavProvider (Dart) has it. */
    val canMove: Boolean
        get() = steps != 1 || configs > 1

    fun take(message: String) {
        val found = ConnectionQuality.of(message)
        when {
            found != null -> quality = found
            // Another connection, another config, or the end of this one.
            message.startsWith(VPN) -> quality = ConnectionQuality.UNKNOWN
            message.startsWith(ITEM) -> {
                quality = ConnectionQuality.UNKNOWN
                configs = count(message.substringAfterLast('/'))
            }
            message.startsWith(STEPS) -> steps = count(message.removePrefix(STEPS))
            message.startsWith(LABEL) -> method = message.removePrefix(LABEL).trim()
        }
    }

    private fun count(number: String) = number.trim().toIntOrNull() ?: 0

    private companion object {
        const val VPN = "Data: VPN "
        const val ITEM = "Data: Config item: "
        const val STEPS = "Data: Config Numbers: "
        const val LABEL = "Data: Config label: "
    }
}
