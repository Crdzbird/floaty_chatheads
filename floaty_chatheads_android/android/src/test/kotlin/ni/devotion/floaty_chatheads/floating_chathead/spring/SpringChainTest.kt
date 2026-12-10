package ni.devotion.floaty_chatheads.floating_chathead.spring

import org.junit.jupiter.api.Test
import kotlin.math.abs
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class SpringChainTest {
    private val system = TestSprings.system(FakeFrameLooper())

    private fun chainOf(count: Int): SpringChain {
        val chain = SpringChain.create(system, 0, 0, 200, 15)
        repeat(count) { chain.addSpring(SimpleSpringListener()) }
        return chain.setControlSpringIndex(count - 1)
    }

    @Test
    fun controlUsesTheMainConfigAndFollowersTheAttachment() {
        val chain = chainOf(3)
        assertEquals(0.0, chain.controlSpring!!.springConfig.tension)
        assertEquals(809.4, chain.allSprings[0].springConfig.tension, 1e-9)
        assertEquals(46.0, chain.allSprings[1].springConfig.friction, 1e-9)
    }

    @Test
    fun followersConvergeOnTheControlSpring() {
        val chain = chainOf(3)
        chain.controlSpring!!.currentValue = 300.0
        repeat(4) { system.advance(TestSprings.FRAME) }
        val (first, second) = chain.allSprings
        assertTrue(abs(300.0 - second.currentValue) < abs(300.0 - first.currentValue))
        TestSprings.runUntilIdle(system)
        chain.allSprings.forEach { assertEquals(300.0, it.currentValue) }
    }

    @Test
    fun followersForwardUpdatesToTheirListener() {
        val chain = SpringChain.create(system, 0, 0, 200, 15)
        val follower = RecordingListener()
        chain.addSpring(follower)
        chain.addSpring(SimpleSpringListener())
        chain.setControlSpringIndex(1)
        chain.controlSpring!!.currentValue = 10.0
        TestSprings.runUntilIdle(system)
        assertEquals(listOf("end", "activate", "update"), follower.events.take(3))
        assertEquals("atRest", follower.events.last())
    }
}
