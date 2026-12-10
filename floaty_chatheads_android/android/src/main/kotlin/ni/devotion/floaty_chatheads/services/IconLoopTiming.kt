package ni.devotion.floaty_chatheads.services

/** Timing rules of a looping chathead icon. */
internal object IconLoopTiming {
    /** Shortest frame interval in ms; about one frame at 60 Hz. */
    const val MIN_INTERVAL_MS = 16L

    /** Clamps a requested frame interval to at least [MIN_INTERVAL_MS]. */
    fun intervalMs(requestedMs: Long): Long = requestedMs.coerceAtLeast(MIN_INTERVAL_MS)

    /** Index of the frame shown after [index] in a loop of [count] frames. */
    fun nextIndex(index: Int, count: Int): Int = if (count <= 0) 0 else (index + 1) % count
}
