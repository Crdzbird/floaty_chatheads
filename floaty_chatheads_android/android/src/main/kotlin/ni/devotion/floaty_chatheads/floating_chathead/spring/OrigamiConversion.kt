package ni.devotion.floaty_chatheads.floating_chathead.spring

/**
 * Converts Origami (Quartz Composer) spring values to the physical tension
 * and friction a [Spring] integrates. A zero Origami value maps to zero.
 */
internal object OrigamiConversion {
    /** Returns the physical tension for the Origami tension [value]. */
    fun tension(value: Double): Double = when (value) {
        0.0 -> 0.0
        else -> (value - 30.0) * 3.62 + 194.0
    }

    /** Returns the physical friction for the Origami friction [value]. */
    fun friction(value: Double): Double = when (value) {
        0.0 -> 0.0
        else -> (value - 8.0) * 3.0 + 25.0
    }
}
