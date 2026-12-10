package ni.devotion.floaty_chatheads.floating_chathead

import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import org.junit.jupiter.api.Test

class FlingVelocityTest {
    @Test
    fun onlyFastReleasesAreFlings() {
        assertTrue(FlingVelocity.isFling(-3501.0))
        assertTrue(FlingVelocity.isFling(3501.0))
        assertFalse(FlingVelocity.isFling(3500.0))
        assertFalse(FlingVelocity.isFling(-20.0))
    }

    @Test
    fun aSlowReleaseHasNoHorizontalVelocity() {
        assertEquals(0.0, FlingVelocity.resolve(1200.0, 300.0, 192, 1080, 26, 5.0))
        assertEquals(0.0, FlingVelocity.resolve(-1200.0, 300.0, 192, 1080, 26, 5.0))
    }

    @Test
    fun aFlingLeftAimsPastTheLeftEdge() {
        assertEquals(-2130.0, FlingVelocity.resolve(-4000.0, 300.0, 192, 1080, 26, 5.0))
        assertEquals(-6630.0, FlingVelocity.resolve(-9000.0, 300.0, 192, 1080, 26, 5.0))
    }

    @Test
    fun aFlingRightAimsPastTheRightEdge() {
        assertEquals(3570.0, FlingVelocity.resolve(4000.0, 300.0, 192, 1080, 26, 5.0))
        assertEquals(8070.0, FlingVelocity.resolve(9000.0, 300.0, 192, 1080, 26, 5.0))
    }
}
