package ni.devotion.floaty_chatheads.floating_chathead.spring

/** [SpringListener] with empty callbacks; override only the ones needed. */
open class SimpleSpringListener : SpringListener {
    override fun onSpringUpdate(spring: Spring) = Unit

    override fun onSpringAtRest(spring: Spring) = Unit

    override fun onSpringActivate(spring: Spring) = Unit

    override fun onSpringEndStateChange(spring: Spring) = Unit
}
