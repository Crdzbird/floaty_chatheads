package ni.devotion.floaty_chatheads.session

import ni.devotion.floaty_chatheads.utils.EntranceAnimation
import ni.devotion.floaty_chatheads.utils.NotificationVisibility
import ni.devotion.floaty_chatheads.utils.PanelAnchor
import ni.devotion.floaty_chatheads.utils.SnapEdge

/**
 * Configuration of the overlay, set by a show and read by the service and
 * the overlay views. Content sizes are Dart sizes, see
 * [ni.devotion.floaty_chatheads.utils.ContentSizeResolver]; the snap
 * margin is in dp and negative values hide part of the bubble.
 */
internal data class OverlaySettings(
    val entryPointLibrary: String? = null,
    val notificationTitle: String = DEFAULT_NOTIFICATION_TITLE,
    val notificationDescription: String? = null,
    val notificationVisibility: NotificationVisibility = NotificationVisibility.PUBLIC,
    val contentWidth: Int? = null,
    val contentHeight: Int? = null,
    val snapEdge: SnapEdge = SnapEdge.BOTH,
    val snapMargin: Float = DEFAULT_SNAP_MARGIN,
    val persistPosition: Boolean = false,
    val entranceAnimation: EntranceAnimation = EntranceAnimation.NONE,
    val panelAnchor: PanelAnchor = PanelAnchor.BELOW,
    val theme: OverlayTheme = OverlayTheme(),
    val semantics: OverlaySemantics = OverlaySemantics(),
    val autoLaunchOnBackground: Boolean = false,
    val persistOnAppClose: Boolean = false,
    val stayReadyInForeground: Boolean = false,
    val debugMode: Boolean = false,
    val keepEngineWarmMs: Long = 0L,
) {
    companion object {
        const val DEFAULT_NOTIFICATION_TITLE = "Floaty Chathead"
        const val DEFAULT_SNAP_MARGIN = -10f
    }
}
