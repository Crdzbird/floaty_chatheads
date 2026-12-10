package ni.devotion.floaty_chatheads.services

/** Chooses which ring buffer an icon frame may be drawn into. */
internal object IconBufferSlots {
    /**
     * Returns the first of [buffers] that is neither [shown] nor [queued],
     * compared by identity, so a bitmap on screen or waiting to be shown
     * is never overwritten. [buffers] must hold at least three items.
     */
    fun <T : Any> firstFree(buffers: List<T>, shown: T?, queued: T?): T =
        buffers.first { it !== shown && it !== queued }
}
