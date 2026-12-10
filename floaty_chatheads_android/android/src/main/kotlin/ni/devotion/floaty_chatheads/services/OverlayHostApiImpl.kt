package ni.devotion.floaty_chatheads.services

import android.view.View
import ni.devotion.floaty_chatheads.generated.overlay.FloatyOverlayHostApi
import ni.devotion.floaty_chatheads.generated.overlay.OverlayPositionMessage
import ni.devotion.floaty_chatheads.session.OverlaySession

/** The host API the overlay's Dart side calls while its overlay is shown. */
internal class OverlayHostApiImpl(private val controller: OverlayController) : FloatyOverlayHostApi {
    override fun resizeContent(width: Long, height: Long) {
        controller.resizeContent(width.toInt(), height.toInt())
    }

    /** Window flags are fixed by the overlay windows; kept for API compatibility. */
    override fun updateFlag(flagIndex: Long) = Unit

    override fun closeOverlay() {
        controller.closeWindow(true)
        OverlaySession.serviceRunning = false
    }

    override fun getOverlayPosition(): OverlayPositionMessage {
        val top = controller.chatHeads?.topChatHead
        return OverlayPositionMessage(
            x = top?.springX?.currentValue ?: 0.0,
            y = top?.springY?.currentValue ?: 0.0,
        )
    }

    override fun updateBadgeFromOverlay(count: Long) {
        controller.chatHeads?.updateBadge(count.toInt())
    }

    override fun getDebugInfo(): Map<String?, Any?> {
        val heads = controller.chatHeads
        val top = heads?.topChatHead
        val info = mutableMapOf<String?, Any?>(
            "debugMode" to OverlaySession.settings.debugMode,
            "toggled" to (heads?.expanded ?: false),
            "captured" to (heads?.captured ?: false),
            "chatHeadCount" to (heads?.heads?.size ?: 0),
            "mainAppConnected" to controller.engine.mainAppConnected,
        )
        if (top != null) {
            info["topSpringXVelocity"] = top.springX.velocity
            info["topSpringYVelocity"] = top.springY.velocity
            info["topSpringXEnd"] = top.springX.endValue
            info["topSpringYEnd"] = top.springY.endValue
            info["topX"] = top.springX.currentValue
            info["topY"] = top.springY.currentValue
        }
        info["contentVisibility"] = when (heads?.content?.visibility) {
            View.VISIBLE -> "VISIBLE"
            View.GONE -> "GONE"
            View.INVISIBLE -> "INVISIBLE"
            else -> "UNKNOWN"
        }
        info["messageLog"] = controller.events.log.snapshot()
        return info
    }
}
