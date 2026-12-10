package ni.devotion.floaty_chatheads.floating_chathead.spring

/**
 * Physical [tension] and [friction] of a [Spring] with unit mass. A
 * tension of zero gives a spring that only decelerates, like a fling.
 */
class SpringConfig(val tension: Double, val friction: Double) {
    companion object {
        /** Config of a newly created [Spring]: Origami tension 40, friction 7. */
        val defaultConfig: SpringConfig = fromOrigamiTensionAndFriction(40.0, 7.0)

        /** Builds a config from Origami tension and friction values. */
        fun fromOrigamiTensionAndFriction(tension: Double, friction: Double): SpringConfig =
            SpringConfig(OrigamiConversion.tension(tension), OrigamiConversion.friction(friction))

        /** Builds a config from Origami bounciness and speed values. */
        fun fromBouncinessAndSpeed(bounciness: Double, speed: Double): SpringConfig {
            val tension = BouncyConversion.tension(speed)
            val friction = BouncyConversion.friction(bounciness, tension)
            return fromOrigamiTensionAndFriction(tension, friction)
        }
    }

    override fun toString(): String = "SpringConfig(tension=$tension, friction=$friction)"
}
