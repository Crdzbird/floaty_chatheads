package ni.devotion.floaty_chatheads.floating_chathead

/**
 * Sizes of the overlay and its panel in px. The overlay window is offset
 * from the physical screen top (status bar), so raw display metrics
 * overshoot; the root view's own size is used once it is laid out.
 */
internal class OverlayBounds(private val root: ChatHeads) {
    fun width(): Int = if (root.width > 0) root.width else root.screenSize().widthPixels

    fun height(): Int = if (root.height > 0) root.height else root.screenSize().heightPixels

    /** Panel width: measured when laid out, else the configured dp, else the screen width. */
    fun panelWidth(): Int {
        if (root.content.width > 0) return root.content.width
        return configuredPx(root.host.settings.contentWidth) ?: root.screenSize().widthPixels
    }

    /** Panel height: measured when laid out, else the configured dp, else the screen height. */
    fun panelHeight(): Int {
        if (root.content.height > 0) return root.content.height
        return configuredPx(root.host.settings.contentHeight) ?: root.screenSize().heightPixels
    }

    private fun configuredPx(dp: Int?): Int? {
        if (dp == null || dp <= 0) return null
        return WindowManagerHelper.dpToPx(dp.toFloat())
    }
}
