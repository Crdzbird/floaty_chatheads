package ni.devotion.floaty_chatheads.session

/** Colors of the bubble, its badge and the close target, plus the overlay palette. */
internal data class OverlayTheme(
    val badgeColor: Int = RED,
    val badgeTextColor: Int = WHITE,
    val bubbleBorderColor: Int? = null,
    val bubbleBorderWidth: Float = 0f,
    val bubbleShadowColor: Int = SHADOW,
    val closeTintColor: Int? = null,
    val overlayPalette: Map<String, Int>? = null,
) {
    private companion object {
        const val RED = 0xFFFF0000.toInt()
        const val WHITE = 0xFFFFFFFF.toInt()
        const val SHADOW = 0x50000000
    }
}
