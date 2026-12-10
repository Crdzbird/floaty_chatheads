package ni.devotion.floaty_chatheads.floating_chathead.spring

/**
 * A row of springs where each spring's end value follows the current
 * value of its neighbour nearer to the control spring, so the springs
 * trail the control spring one after another. The control spring uses
 * the main config, every other spring the attachment config. Each spring
 * forwards its callbacks to the listener it was added with.
 */
class SpringChain private constructor(
    private val system: SpringSystem,
    private val mainConfig: SpringConfig,
    private val attachmentConfig: SpringConfig,
) : SpringListener {
    companion object {
        private val sharedSystem: SpringSystem by lazy { SpringSystem.create() }

        /**
         * Creates a chain on a shared Choreographer driven system. Tensions
         * and frictions are Origami values.
         */
        fun create(
            mainTension: Int,
            mainFriction: Int,
            attachmentTension: Int,
            attachmentFriction: Int,
        ): SpringChain = create(sharedSystem, mainTension, mainFriction, attachmentTension, attachmentFriction)

        /** Creates a chain whose springs live in [system]. */
        internal fun create(
            system: SpringSystem,
            mainTension: Int,
            mainFriction: Int,
            attachmentTension: Int,
            attachmentFriction: Int,
        ): SpringChain = SpringChain(
            system,
            SpringConfig.fromOrigamiTensionAndFriction(mainTension.toDouble(), mainFriction.toDouble()),
            SpringConfig.fromOrigamiTensionAndFriction(attachmentTension.toDouble(), attachmentFriction.toDouble()),
        )
    }

    private val springs = ArrayList<Spring>()
    private val listeners = ArrayList<SpringListener>()
    private var controlIndex = 0

    /** Every spring of the chain in the order added. */
    val allSprings: List<Spring> get() = springs

    /** The spring the others follow, or null while the chain is empty. */
    val controlSpring: Spring? get() = springs.getOrNull(controlIndex)

    /** Appends a spring whose callbacks go to [listener]. */
    fun addSpring(listener: SpringListener): SpringChain {
        val spring = system.createSpring()
        spring.springConfig = attachmentConfig
        spring.addListener(this)
        springs.add(spring)
        listeners.add(listener)
        return this
    }

    /** Makes the spring at [index] the control spring. */
    fun setControlSpringIndex(index: Int): SpringChain {
        controlIndex = index
        springs.forEach { it.springConfig = attachmentConfig }
        controlSpring?.springConfig = mainConfig
        return this
    }

    override fun onSpringUpdate(spring: Spring) {
        val index = springs.indexOf(spring)
        if (index < 0) return
        if (index <= controlIndex) springs.getOrNull(index - 1)?.endValue = spring.currentValue
        if (index >= controlIndex) springs.getOrNull(index + 1)?.endValue = spring.currentValue
        listeners[index].onSpringUpdate(spring)
    }

    override fun onSpringAtRest(spring: Spring) {
        listenerOf(spring)?.onSpringAtRest(spring)
    }

    override fun onSpringActivate(spring: Spring) {
        listenerOf(spring)?.onSpringActivate(spring)
    }

    override fun onSpringEndStateChange(spring: Spring) {
        listenerOf(spring)?.onSpringEndStateChange(spring)
    }

    private fun listenerOf(spring: Spring): SpringListener? = listeners.getOrNull(springs.indexOf(spring))
}
