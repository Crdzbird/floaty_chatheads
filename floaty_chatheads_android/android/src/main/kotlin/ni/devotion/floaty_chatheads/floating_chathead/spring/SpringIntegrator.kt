package ni.devotion.floaty_chatheads.floating_chathead.spring

/**
 * Advances a unit mass spring by fixed steps with classic fourth order
 * Runge-Kutta. The acceleration is tension * (end - x) - friction * v.
 */
internal class SpringIntegrator {
    /** Position after the last [step]. */
    var position = 0.0

    /** Velocity in units per second after the last [step]. */
    var velocity = 0.0

    /** Advances [position] and [velocity] by [dt] seconds towards [end]. */
    fun step(config: SpringConfig, end: Double, dt: Double) {
        val k = config.tension
        val c = config.friction
        val x1 = position
        val v1 = velocity
        val a1 = k * (end - x1) - c * v1
        val x2 = x1 + v1 * dt * 0.5
        val v2 = v1 + a1 * dt * 0.5
        val a2 = k * (end - x2) - c * v2
        val x3 = x1 + v2 * dt * 0.5
        val v3 = v1 + a2 * dt * 0.5
        val a3 = k * (end - x3) - c * v3
        val x4 = x1 + v3 * dt
        val v4 = v1 + a3 * dt
        val a4 = k * (end - x4) - c * v4
        position = x1 + dt / 6.0 * (v1 + 2.0 * v2 + 2.0 * v3 + v4)
        velocity = v1 + dt / 6.0 * (a1 + 2.0 * a2 + 2.0 * a3 + a4)
    }
}
