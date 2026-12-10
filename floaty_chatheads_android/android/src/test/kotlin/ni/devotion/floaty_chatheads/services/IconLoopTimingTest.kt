package ni.devotion.floaty_chatheads.services

import org.junit.jupiter.api.Test
import kotlin.test.assertEquals

class IconLoopTimingTest {

    @Test
    fun intervalIsClampedToOneFrame() {
        assertEquals(IconLoopTiming.MIN_INTERVAL_MS, IconLoopTiming.intervalMs(0))
        assertEquals(IconLoopTiming.MIN_INTERVAL_MS, IconLoopTiming.intervalMs(-5))
        assertEquals(100L, IconLoopTiming.intervalMs(100))
    }

    @Test
    fun indexWrapsAround() {
        assertEquals(1, IconLoopTiming.nextIndex(0, 3))
        assertEquals(0, IconLoopTiming.nextIndex(2, 3))
        assertEquals(0, IconLoopTiming.nextIndex(0, 0))
    }
}
