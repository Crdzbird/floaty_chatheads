package ni.devotion.floaty_chatheads.floating_chathead.spring

import org.junit.jupiter.api.Test
import kotlin.math.cos
import kotlin.math.exp
import kotlin.math.sin
import kotlin.math.sqrt
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class SpringTest {
    private val system = TestSprings.system(FakeFrameLooper())

    private fun spring(config: SpringConfig) = system.createSpring().also { it.springConfig = config }

    @Test
    fun settlesExactlyAtTheEndValue() {
        val spring = spring(SpringConfig.fromOrigamiTensionAndFriction(60.0, 7.5))
        spring.endValue = 500.0
        val frames = TestSprings.runUntilIdle(system)
        assertTrue(frames in 2 until 1000)
        assertTrue(spring.isAtRest)
        assertEquals(500.0, spring.currentValue)
        assertEquals(0.0, spring.velocity)
    }

    @Test
    fun followsTheDampedOscillatorSolution() {
        val config = SpringConfig.fromOrigamiTensionAndFriction(60.0, 7.5)
        val spring = spring(config)
        spring.endValue = 100.0
        repeat(6) { system.advance(TestSprings.FRAME) }
        val t = 6 * TestSprings.FRAME
        val decay = config.friction / 2.0
        val omega = sqrt(config.tension - decay * decay)
        val expected = 100.0 - 100.0 * exp(-decay * t) * (cos(omega * t) + decay / omega * sin(omega * t))
        assertEquals(expected, spring.currentValue, 0.05)
    }

    @Test
    fun zeroTensionCoastsToAStopAndRestsThere() {
        val spring = spring(SpringConfig.fromOrigamiTensionAndFriction(0.0, 5.0))
        spring.velocity = 1600.0
        val speeds = ArrayList<Double>()
        val positions = ArrayList<Double>()
        while (!spring.isAtRest) {
            system.advance(TestSprings.FRAME)
            speeds.add(spring.velocity)
            positions.add(spring.currentValue)
        }
        assertTrue(speeds.dropLast(1).zipWithNext().all { (a, b) -> b < a })
        assertTrue(positions.zipWithNext().all { (a, b) -> b >= a })
        assertEquals(100.0, spring.currentValue, 0.01)
        assertEquals(spring.currentValue, spring.endValue)
    }

    @Test
    fun settingTheCurrentValuePutsTheSpringAtRest() {
        val spring = spring(SpringConfig.defaultConfig)
        val seen = ArrayList<Double>()
        spring.addListener(object : SimpleSpringListener() {
            override fun onSpringUpdate(spring: Spring) {
                seen.add(spring.currentValue)
            }
        })
        spring.endValue = 100.0
        system.advance(TestSprings.FRAME)
        spring.currentValue = 42.0
        assertEquals(42.0, seen.last())
        assertTrue(spring.isAtRest)
        assertEquals(42.0, spring.endValue)
        assertEquals(0.0, spring.velocity)
        TestSprings.runUntilIdle(system)
        assertEquals(42.0, spring.currentValue)
    }

    @Test
    fun listenersSeeActivateThenUpdatesThenRest() {
        val spring = spring(SpringConfig.defaultConfig)
        val listener = RecordingListener()
        spring.addListener(listener)
        spring.endValue = 10.0
        TestSprings.runUntilIdle(system)
        val events = listener.events
        assertEquals(listOf("end", "activate", "update"), events.take(3))
        assertEquals(listOf("update", "atRest"), events.takeLast(2))
        assertEquals(1, events.count { it == "activate" })
        assertEquals(1, events.count { it == "atRest" })
    }

    @Test
    fun aLongFrameGapIsClamped() {
        val spring = spring(SpringConfig.fromOrigamiTensionAndFriction(0.0, 5.0))
        spring.velocity = 1000.0
        system.advance(5.0)
        assertTrue(spring.currentValue < 1000.0 * Spring.MAX_FRAME_SECONDS)
    }

    @Test
    fun aDestroyedSpringStopsNotifying() {
        val spring = spring(SpringConfig.defaultConfig)
        val listener = RecordingListener()
        spring.addListener(listener)
        spring.destroy()
        spring.endValue = 10.0
        TestSprings.runUntilIdle(system)
        assertTrue(listener.events.isEmpty())
        assertTrue(system.isIdle)
    }
}
