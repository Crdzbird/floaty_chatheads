package ni.devotion.floaty_chatheads.floating_chathead

import ni.devotion.floaty_chatheads.utils.PanelAnchor

/**
 * Pure layout of the expanded overlay: the bubble row along the top or
 * bottom edge and the content panel next to the active bubble. Sizes are
 * in px.
 */
internal object ExpandedLayout {
    /** Fixed sizes the layout depends on. */
    data class Metrics(
        val headSize: Int,
        val marginTop: Float,
        val rowPadding: Int,
        val bottomGap: Int,
    )

    /** Where the panel goes and the point it scales from. */
    data class PanelFrame(val x: Float, val y: Float, val pivotX: Float, val pivotY: Float)

    /** X of the bubble at [index] of [count] in the right-aligned row. */
    fun rowX(index: Int, count: Int, bubbleWidth: Int, overlayWidth: Int, metrics: Metrics): Double =
        overlayWidth - bubbleWidth.toDouble() -
            (count - 1 - index) * (bubbleWidth + metrics.rowPadding).toDouble()

    /** Y of the bubble row for the resolved [anchor]. */
    fun rowY(anchor: PanelAnchor, overlayHeight: Int, metrics: Metrics): Double = when (anchor) {
        PanelAnchor.ABOVE -> overlayHeight - metrics.headSize - metrics.bottomGap.toDouble()
        else -> metrics.marginTop.toDouble()
    }

    /**
     * Resolves [configured]: AUTO is BELOW when a panel of [panelHeight]
     * fits under the top bubble row of an overlay [overlayHeight] high,
     * otherwise ABOVE.
     */
    fun resolveAnchor(
        configured: PanelAnchor,
        panelHeight: Int,
        overlayHeight: Int,
        metrics: Metrics,
    ): PanelAnchor {
        if (configured != PanelAnchor.AUTO) return configured
        val rowBottom = metrics.marginTop + metrics.headSize
        if (rowBottom + metrics.marginTop + panelHeight <= overlayHeight) return PanelAnchor.BELOW
        return PanelAnchor.ABOVE
    }

    /**
     * Places a [panelWidth] by [panelHeight] panel right-aligned with the
     * bubble at ([bubbleX], [bubbleY]), below or above it for [anchor],
     * kept inside an overlay of [overlayWidth] by [overlayHeight].
     */
    fun panelFrame(
        bubbleX: Float,
        bubbleY: Float,
        bubbleWidth: Int,
        bubbleHeight: Int,
        panelWidth: Int,
        panelHeight: Int,
        overlayWidth: Int,
        overlayHeight: Int,
        anchor: PanelAnchor,
        marginTop: Float,
    ): PanelFrame {
        val rawX = bubbleX + bubbleWidth - panelWidth
        val maxX = (overlayWidth - panelWidth).toFloat().coerceAtLeast(0f)
        val rawY = when (anchor) {
            PanelAnchor.ABOVE -> bubbleY - marginTop - panelHeight
            else -> bubbleY + bubbleHeight + marginTop
        }
        val maxY = (overlayHeight - panelHeight).toFloat().coerceAtLeast(0f)
        val x = rawX.coerceIn(0f, maxX)
        val y = rawY.coerceIn(0f, maxY)
        val pivotX = (bubbleX + bubbleWidth / 2f - x).coerceIn(0f, panelWidth.toFloat())
        val pivotY = if (anchor == PanelAnchor.ABOVE) panelHeight.toFloat() else 0f
        return PanelFrame(x, y, pivotX, pivotY)
    }
}
