package ni.devotion.floaty_chatheads.floating_chathead.spring

import java.util.concurrent.CopyOnWriteArraySet

/**
 * Owns a set of [Spring]s and advances the active ones together once per
 * frame. Its [FrameLooper] runs only while some spring is active. Each
 * frame calls every [SpringSystemListener.onBeforeIntegrate], advances the
 * active springs, then calls every [SpringSystemListener.onAfterIntegrate].
 * Use from the main thread only.
 */
class SpringSystem internal constructor(looperFactory: ((Double) -> Unit) -> FrameLooper) {
    companion object {
        /** Creates a system driven by the main thread's Choreographer. */
        fun create(): SpringSystem = SpringSystem { ChoreographerFrameLooper(it) }
    }

    private val looper = looperFactory { advance(it) }
    private val activeSprings = LinkedHashSet<Spring>()
    private val frameSprings = ArrayList<Spring>()
    private val listeners = CopyOnWriteArraySet<SpringSystemListener>()

    /** True while no spring is active and the looper is stopped. */
    var isIdle = true
        private set

    /** Creates a spring at rest at zero with [SpringConfig.defaultConfig]. */
    fun createSpring(): Spring = Spring(this)

    /** Adds [listener] to the per-frame hooks. */
    fun addListener(listener: SpringSystemListener) {
        listeners.add(listener)
    }

    /** Removes [listener] from the per-frame hooks. */
    fun removeListener(listener: SpringSystemListener) {
        listeners.remove(listener)
    }

    /** Removes every per-frame hook. */
    fun removeAllListeners() = listeners.clear()

    /**
     * Runs one frame of [seconds]: the before hooks, every active spring,
     * then the after hooks. Stops the looper once nothing is active.
     */
    fun advance(seconds: Double) {
        listeners.forEach { it.onBeforeIntegrate(this) }
        frameSprings.clear()
        frameSprings.addAll(activeSprings)
        frameSprings.forEach { spring ->
            if (spring.isDestroyed) return@forEach
            if (spring.needsAdvance) spring.advance(seconds) else activeSprings.remove(spring)
        }
        frameSprings.clear()
        if (activeSprings.isEmpty()) isIdle = true
        listeners.forEach { it.onAfterIntegrate(this) }
        if (isIdle) looper.stop()
    }

    internal fun activate(spring: Spring) {
        if (spring.isDestroyed) return
        activeSprings.add(spring)
        if (!isIdle) return
        isIdle = false
        looper.start()
    }

    internal fun deregister(spring: Spring) {
        activeSprings.remove(spring)
    }
}
