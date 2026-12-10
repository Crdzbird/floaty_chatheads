package ni.devotion.floaty_chatheads.floating_chathead

import ni.devotion.floaty_chatheads.floating_chathead.spring.SimpleSpringListener
import ni.devotion.floaty_chatheads.floating_chathead.spring.Spring
import ni.devotion.floaty_chatheads.floating_chathead.spring.SpringChain

/**
 * The bubbles in stacking order and the spring chains that make the
 * collapsed stack trail the top bubble.
 */
internal class HeadStack(private val state: ChatHeadsState) {
    val heads = ArrayList<ChatHead>()

    var top: ChatHead? = null
        private set

    private var horizontalChain: SpringChain? = null
    private var verticalChain: SpringChain? = null

    val active: ChatHead? get() = heads.find { it.isActive }

    fun find(id: String): ChatHead? = heads.find { it.id == id }

    fun setTop(head: ChatHead) {
        top?.isTop = false
        head.isTop = true
        top = head
    }

    /** Horizontal offset of the bubble at [index] from the top bubble in the collapsed stack. */
    fun stackOffset(index: Int): Int =
        (heads.size - 1 - index) * ChatHeadMetrics.CHAT_HEAD_PADDING * if (state.onRight) 1 else -1

    /** Moves the chain control springs with [spring] when it belongs to the top bubble. */
    fun followTop(head: ChatHead, spring: Spring) {
        if (head != top) return
        if (spring == head.springX) horizontalChain?.controlSpring?.let { it.currentValue = spring.currentValue }
        if (spring == head.springY) verticalChain?.controlSpring?.let { it.currentValue = spring.currentValue }
    }

    /** Builds new chains for the current bubbles, the top bubble controlling them. */
    fun rebuildChains() {
        destroyChains()
        val horizontal = SpringChain.create(0, 0, 200, 15)
        val vertical = SpringChain.create(0, 0, 200, 15)
        horizontalChain = horizontal
        verticalChain = vertical
        heads.forEachIndexed { index, element ->
            element.z = index.toFloat()
            if (element.isTop) {
                horizontal.addSpring(object : SimpleSpringListener() { })
                vertical.addSpring(object : SimpleSpringListener() { })
                element.z = heads.size.toFloat()
                horizontal.setControlSpringIndex(index)
                vertical.setControlSpringIndex(index)
                return@forEachIndexed
            }
            horizontal.addSpring(trailX(element, index))
            vertical.addSpring(trailY(element))
        }
    }

    private fun trailX(element: ChatHead, index: Int) = object : SimpleSpringListener() {
        override fun onSpringUpdate(spring: Spring) {
            if (state.expanded || state.blockAnim) return
            if (state.collapsing) {
                element.springX.endValue = spring.endValue + stackOffset(index)
                return
            }
            element.springX.currentValue = spring.currentValue + stackOffset(index)
        }
    }

    private fun trailY(element: ChatHead) = object : SimpleSpringListener() {
        override fun onSpringUpdate(spring: Spring) {
            if (!state.expanded && !state.blockAnim) element.springY.currentValue = spring.currentValue
        }
    }

    fun destroyChains() {
        horizontalChain?.allSprings?.forEach { it.destroy() }
        verticalChain?.allSprings?.forEach { it.destroy() }
        verticalChain = null
        horizontalChain = null
    }

    /** Destroys the chains and the springs of every bubble. */
    fun destroy() {
        destroyChains()
        heads.forEach { it.destroySprings() }
    }
}
