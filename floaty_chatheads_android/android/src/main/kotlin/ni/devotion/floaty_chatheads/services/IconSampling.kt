package ni.devotion.floaty_chatheads.services

/** Picks decode sample sizes so icons are not decoded far above their display size. */
internal object IconSampling {
    /**
     * Returns the largest power of two that keeps both sides of a
     * [width] x [height] image at or above [targetPx] once divided by it.
     * Returns 1 when the size is unknown or already small.
     */
    fun sampleSize(width: Int, height: Int, targetPx: Int): Int {
        if (width <= 0 || height <= 0 || targetPx <= 0) return 1
        var size = 1
        while (width / (size * 2) >= targetPx && height / (size * 2) >= targetPx) {
            size *= 2
        }
        return size
    }
}
