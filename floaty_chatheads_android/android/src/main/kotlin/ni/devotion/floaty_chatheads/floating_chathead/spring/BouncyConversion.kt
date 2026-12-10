package ni.devotion.floaty_chatheads.floating_chathead.spring

/**
 * Origami bounciness and speed conversion. Bounciness and speed are
 * normalised, speed is projected to an Origami tension, and the Origami
 * friction is eased from the friction that would just avoid any bounce
 * towards almost none as bounciness grows.
 */
internal object BouncyConversion {
    private const val INPUT_SCALE = 1.7
    private const val INPUT_RANGE = 20.0
    private const val MAX_BOUNCE = 0.8
    private const val MIN_TENSION = 0.5
    private const val MAX_TENSION = 200.0
    private const val MIN_FRICTION = 0.01

    /** Returns the Origami tension for [speed]. */
    fun tension(speed: Double): Double {
        val normal = speed / INPUT_SCALE / INPUT_RANGE
        return MIN_TENSION + normal * (MAX_TENSION - MIN_TENSION)
    }

    /** Returns the Origami friction for [bounciness] at the Origami [tension]. */
    fun friction(bounciness: Double, tension: Double): Double {
        val bounce = bounciness / INPUT_SCALE / INPUT_RANGE * MAX_BOUNCE
        val eased = 2.0 * bounce - bounce * bounce
        return eased * MIN_FRICTION + (1.0 - eased) * noBounceFriction(tension)
    }

    /** Cubic fit of the smallest Origami friction without overshoot at [tension]. */
    fun noBounceFriction(tension: Double): Double {
        val t = tension
        if (t <= 18.0) return 0.0007 * t * t * t - 0.031 * t * t + 0.64 * t + 1.28
        if (t <= 44.0) return 0.000044 * t * t * t - 0.006 * t * t + 0.36 * t + 2.0
        return 0.00000045 * t * t * t - 0.000332 * t * t + 0.1078 * t + 5.84
    }
}
