package ni.devotion.floaty_chatheads.floating_chathead.spring

import java.util.concurrent.CopyOnWriteArraySet
import kotlin.math.abs
import kotlin.math.min

/**
 * A unit mass spring pulling [currentValue] towards [endValue]. Created by
 * [SpringSystem.createSpring], which advances it once per frame while it
 * is active and notifies its [SpringListener]s.
 */
class Spring internal constructor(private val system: SpringSystem) {
    internal companion object {
        /** Fixed integration step in seconds. */
        const val STEP_SECONDS = 0.001

        /** Longest frame gap integrated at once; longer gaps are clamped. */
        const val MAX_FRAME_SECONDS = 0.064

        /** Slack that keeps rounding in the frame time from dropping a step. */
        const val STEP_SLACK_SECONDS = 1e-9

        /** Speed and distance below which the spring is at rest. */
        const val REST_THRESHOLD = 0.005
    }

    private val state = SpringIntegrator()
    private val listeners = CopyOnWriteArraySet<SpringListener>()
    private var end = 0.0
    private var pendingSeconds = 0.0
    private var wasAtRest = true
    private var destroyed = false

    /** Tension and friction used from the next step on. */
    var springConfig: SpringConfig = SpringConfig.defaultConfig

    /**
     * Position of the spring. Setting it moves the spring there at rest,
     * with no velocity and the end value at the same place, and notifies
     * [SpringListener.onSpringUpdate] at once.
     */
    var currentValue: Double
        get() = state.position
        set(value) {
            state.position = value
            system.activate(this)
            listeners.forEach { it.onSpringUpdate(this) }
            setAtRest()
        }

    /** Value the spring moves towards; a change activates the spring. */
    var endValue: Double
        get() = end
        set(value) {
            if (end == value && isAtRest) return
            end = value
            system.activate(this)
            listeners.forEach { it.onSpringEndStateChange(this) }
        }

    /** Velocity in units per second; a change activates the spring. */
    var velocity: Double
        get() = state.velocity
        set(value) {
            if (state.velocity == value) return
            state.velocity = value
            system.activate(this)
        }

    /** True when slow and at its end value, or only slow without tension. */
    val isAtRest: Boolean
        get() = abs(state.velocity) <= REST_THRESHOLD &&
            (abs(end - state.position) <= REST_THRESHOLD || springConfig.tension == 0.0)

    /** Stops the spring where it is: no velocity, end value at the current value. */
    fun setAtRest(): Spring {
        end = state.position
        state.velocity = 0.0
        return this
    }

    /** Adds [listener] and returns this spring. */
    fun addListener(listener: SpringListener): Spring = apply { listeners.add(listener) }

    /** Removes [listener] and returns this spring. */
    fun removeListener(listener: SpringListener): Spring = apply { listeners.remove(listener) }

    /** Removes every listener. */
    fun removeAllListeners() = listeners.clear()

    /** Drops the listeners and detaches the spring; later changes do not animate. */
    fun destroy() {
        destroyed = true
        listeners.clear()
        system.deregister(this)
    }

    internal val isDestroyed: Boolean get() = destroyed

    /** True while the system still has to advance this spring. */
    internal val needsAdvance: Boolean get() = !isAtRest || !wasAtRest

    /** Integrates [seconds] of motion and notifies the listeners. */
    internal fun advance(seconds: Double) {
        if (isAtRest && wasAtRest) return
        pendingSeconds += min(seconds, MAX_FRAME_SECONDS).coerceAtLeast(0.0)
        while (pendingSeconds >= STEP_SECONDS - STEP_SLACK_SECONDS) {
            pendingSeconds -= STEP_SECONDS
            state.step(springConfig, end, STEP_SECONDS)
        }
        val resting = isAtRest
        if (resting) settle()
        val activated = wasAtRest
        wasAtRest = resting
        listeners.forEach {
            if (activated) it.onSpringActivate(this)
            it.onSpringUpdate(this)
            if (resting) it.onSpringAtRest(this)
        }
    }

    private fun settle() {
        when (springConfig.tension) {
            0.0 -> end = state.position
            else -> state.position = end
        }
        state.velocity = 0.0
        pendingSeconds = 0.0
    }
}
