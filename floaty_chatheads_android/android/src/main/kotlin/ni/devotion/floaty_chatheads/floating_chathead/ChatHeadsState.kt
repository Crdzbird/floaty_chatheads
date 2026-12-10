package ni.devotion.floaty_chatheads.floating_chathead

import ni.devotion.floaty_chatheads.utils.PanelAnchor

/** Gesture and layout state shared by [ChatHeads] and its helpers. */
internal class ChatHeadsState {
    /** True while the bubble row and the panel are shown. */
    var expanded = false

    /** True from a collapse until the top bubble rests again. */
    var collapsing = false

    /** True while a finger drags the collapsed bubble. */
    var moving = false

    /** True once a drag was released, until the next touch starts. */
    var wasMoving = false

    /** True while the top bubble is held by the close target. */
    var captured = false

    /** True for a moment after the bubble was pulled off the close target. */
    var movingOutOfClose = false

    /** True after a bubble was added, so the stack springs do not drag the new layout. */
    var blockAnim = false

    /** True when the collapsed bubble is snapped to the right edge. */
    var onRight = false

    /** True when the bubble position changed and is saved once its springs rest. */
    var positionDirty = false

    /** Y of the collapsed bubble at the last touch, restored on collapse. */
    var initialY = 0f

    /** Spring velocities right after the last release. */
    var releaseVelocityX = 0.0
    var releaseVelocityY = 0.0

    /** Anchor resolved once per expand, so AUTO cannot flip during an animation. */
    var anchor = PanelAnchor.BELOW
}
