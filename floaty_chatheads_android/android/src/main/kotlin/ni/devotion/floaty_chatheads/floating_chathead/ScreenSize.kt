package ni.devotion.floaty_chatheads.floating_chathead

/** Usable overlay area in pixels. */
data class ScreenSize(val widthPixels: Int, val heightPixels: Int) {
    companion object {
        /**
         * The area of a window [width] by [height] pixels that is not
         * covered by navigation bars or display cutouts, given their
         * insets on each side.
         */
        fun usable(
            width: Int,
            height: Int,
            left: Int,
            top: Int,
            right: Int,
            bottom: Int,
        ): ScreenSize = ScreenSize(
            (width - left - right).coerceAtLeast(0),
            (height - top - bottom).coerceAtLeast(0),
        )
    }
}
