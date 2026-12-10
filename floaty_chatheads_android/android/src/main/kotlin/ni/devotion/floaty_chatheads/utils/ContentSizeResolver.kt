package ni.devotion.floaty_chatheads.utils

import android.view.ViewGroup

/**
 * Maps a content size from Dart to a layout size in pixels. `null` wraps
 * the content, [HALF_SCREEN] is half of [screenPx], any other value of 0
 * or less fills the screen, and a positive value is in dp.
 */
object ContentSizeResolver {
    /** Size value Dart sends for half of the screen. */
    const val HALF_SCREEN = -2

    fun resolve(value: Int?, screenPx: Int, dpToPx: (Int) -> Int): Int = when {
        value == null -> ViewGroup.LayoutParams.WRAP_CONTENT
        value == HALF_SCREEN -> screenPx / 2
        value <= 0 -> ViewGroup.LayoutParams.MATCH_PARENT
        else -> dpToPx(value)
    }
}
