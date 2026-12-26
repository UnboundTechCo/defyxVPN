package de.unboundtech.defyxvpn

/**
 * How the core last found the connection in use, from its "Data: Connection
 * quality: <word>" message, the worse the later. CoreConnectionQuality (Dart)
 * reads the same words.
 */
internal enum class ConnectionQuality(private val word: String) {
    UNKNOWN("unknown"),
    OK("ok"),
    SLOW("slow"),
    FAILING("failing"),
    DEAD("dead");

    /** Whether the user is told, and offered another config. */
    val isBad: Boolean
        get() = this >= SLOW

    /** The core's message that says so. */
    val message: String
        get() = PREFIX + word

    companion object {
        private const val PREFIX = "Data: Connection quality: "

        /** The quality [message] names, or null for any other message. */
        fun of(message: String): ConnectionQuality? {
            if (!message.startsWith(PREFIX)) return null
            val word = message.removePrefix(PREFIX).trim()
            return entries.find { it.word == word } ?: UNKNOWN
        }
    }
}
