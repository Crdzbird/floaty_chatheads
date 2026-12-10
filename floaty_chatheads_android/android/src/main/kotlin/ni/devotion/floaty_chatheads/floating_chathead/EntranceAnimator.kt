package ni.devotion.floaty_chatheads.floating_chathead

import android.view.animation.OvershootInterpolator
import ni.devotion.floaty_chatheads.utils.EntranceAnimation

/** Plays the configured entrance animation of a bubble added to the stack. */
internal object EntranceAnimator {
    private const val POP_DURATION_MS = 350L
    private const val FADE_DURATION_MS = 400L
    private const val POP_OVERSHOOT = 1.2f

    /** Animates [head] in; a slide ends at [restX]. */
    fun play(root: ChatHeads, head: ChatHead, restX: Double) {
        when (root.host.settings.entranceAnimation) {
            EntranceAnimation.POP -> {
                head.scaleX = 0f
                head.scaleY = 0f
                head.animate()
                    .scaleX(1f).scaleY(1f)
                    .setDuration(POP_DURATION_MS)
                    .setInterpolator(OvershootInterpolator(POP_OVERSHOOT))
                    .start()
            }
            EntranceAnimation.SLIDE_FROM_EDGE -> {
                val startX = if (root.state.onRight) {
                    root.screenSize().widthPixels.toDouble() + head.width
                } else {
                    -(head.width.toDouble() * 2)
                }
                head.springX.currentValue = startX
                head.springX.springConfig = SpringConfigs.NOT_DRAGGING
                head.springX.endValue = restX
            }
            EntranceAnimation.FADE -> {
                head.alpha = 0f
                head.animate().alpha(1f).setDuration(FADE_DURATION_MS).start()
            }
            EntranceAnimation.NONE -> Unit
        }
    }
}
