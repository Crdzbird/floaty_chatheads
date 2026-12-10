package ni.devotion.floaty_chatheads.floating_chathead.spring

/** Receives the state changes of a [Spring]. Called on the main thread. */
interface SpringListener {
    /** The spring moved, or its current value was set. */
    fun onSpringUpdate(spring: Spring)

    /** The spring came to rest. */
    fun onSpringAtRest(spring: Spring)

    /** The spring left rest and started advancing. */
    fun onSpringActivate(spring: Spring)

    /** The spring's end value changed. */
    fun onSpringEndStateChange(spring: Spring)
}
