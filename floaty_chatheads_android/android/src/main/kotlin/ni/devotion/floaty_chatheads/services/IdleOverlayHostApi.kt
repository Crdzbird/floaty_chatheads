package ni.devotion.floaty_chatheads.services

import ni.devotion.floaty_chatheads.generated.overlay.FloatyOverlayHostApi
import ni.devotion.floaty_chatheads.generated.overlay.OverlayPositionMessage

/**
 * Overlay host API for an engine that is running but not shown, such as a
 * prewarmed or kept-warm engine. Calls do nothing and queries return the
 * empty answer, so overlay code that runs early never gets channel errors.
 */
internal object IdleOverlayHostApi : FloatyOverlayHostApi {
    override fun resizeContent(width: Long, height: Long) = Unit

    override fun updateFlag(flagIndex: Long) = Unit

    override fun closeOverlay() = Unit

    override fun getOverlayPosition() = OverlayPositionMessage(x = 0.0, y = 0.0)

    override fun updateBadgeFromOverlay(count: Long) = Unit

    override fun getDebugInfo(): Map<String?, Any?> = emptyMap()
}
