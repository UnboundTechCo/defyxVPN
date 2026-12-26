package de.unboundtech.defyxvpn

/**
 * What the VPN's notification shows: [text], the [buttons] under it, and
 * whether it pops up on the screen or only changes.
 */
internal data class Notice(
    val text: String,
    val buttons: List<NoticeButton> = emptyList(),
    val popsUp: Boolean = false,
)

internal data class NoticeButton(val label: String, val action: NoticeAction)

/** What a button asks of DefyxVpnService, by the action of its intent. */
internal enum class NoticeAction(val intent: String) {
    NEXT_CONFIG("ACTION_NEXT_CONFIG"),
    DISCONNECT("ACTION_DISCONNECT_VPN"),
}
