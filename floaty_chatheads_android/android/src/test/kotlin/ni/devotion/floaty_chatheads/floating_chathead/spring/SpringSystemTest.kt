package ni.devotion.floaty_chatheads.floating_chathead.spring

import org.junit.jupiter.api.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class SpringSystemTest {
    private val looper = FakeFrameLooper()
    private val system = TestSprings.system(looper)

    @Test
    fun hooksRunOncePerFrameAroundAllSprings() {
        val order = ArrayList<String>()
        system.addListener(object : SpringSystemListener {
            override fun onBeforeIntegrate(springSystem: SpringSystem) {
                order.add("before")
            }

            override fun onAfterIntegrate(springSystem: SpringSystem) {
                order.add("after")
            }
        })
        val springs = List(3) { system.createSpring() }
        springs.forEachIndexed { index, spring ->
            spring.addListener(object : SimpleSpringListener() {
                override fun onSpringUpdate(spring: Spring) {
                    order.add("spring$index")
                }
            })
            spring.endValue = 50.0 * (index + 1)
        }
        system.advance(TestSprings.FRAME)
        assertEquals(listOf("before", "spring0", "spring1", "spring2", "after"), order)
    }

    @Test
    fun looperRunsOnlyWhileASpringIsActive() {
        assertFalse(looper.running)
        val spring = system.createSpring()
        spring.endValue = 20.0
        assertTrue(looper.running)
        TestSprings.runUntilIdle(system)
        assertFalse(looper.running)
        assertEquals(1, looper.starts)
        spring.endValue = 0.0
        assertTrue(looper.running)
        assertEquals(2, looper.starts)
    }

    @Test
    fun aSpringStartedFromAnAfterHookKeepsTheLooperRunning() {
        val spring = system.createSpring()
        var kicked = false
        system.addListener(object : SpringSystemListener {
            override fun onBeforeIntegrate(springSystem: SpringSystem) = Unit

            override fun onAfterIntegrate(springSystem: SpringSystem) {
                if (kicked) return
                kicked = true
                spring.endValue = 5.0
            }
        })
        system.createSpring().currentValue = 1.0
        system.advance(TestSprings.FRAME)
        assertTrue(looper.running)
        TestSprings.runUntilIdle(system)
        assertEquals(5.0, spring.currentValue)
    }

    @Test
    fun removedListenersAreNotCalled() {
        var calls = 0
        system.addListener(object : SpringSystemListener {
            override fun onBeforeIntegrate(springSystem: SpringSystem) {
                calls++
            }

            override fun onAfterIntegrate(springSystem: SpringSystem) {
                calls++
            }
        })
        system.removeAllListeners()
        system.createSpring().endValue = 1.0
        TestSprings.runUntilIdle(system)
        assertEquals(0, calls)
    }
}
