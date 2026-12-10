package ni.devotion.floaty_chatheads.session

import android.graphics.Bitmap

/**
 * Decoded icons of the overlay. [closeIsWidget] is true when the close
 * icon was rendered from a widget, so it is drawn at the full close size.
 */
internal data class OverlayIcons(
    val bubble: Bitmap? = null,
    val close: Bitmap? = null,
    val closeBackground: Bitmap? = null,
    val closeIsWidget: Boolean = false,
    val notification: Bitmap? = null,
)
