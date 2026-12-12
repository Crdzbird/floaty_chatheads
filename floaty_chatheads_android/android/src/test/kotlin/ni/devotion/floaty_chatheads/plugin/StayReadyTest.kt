package ni.devotion.floaty_chatheads.plugin

import ni.devotion.floaty_chatheads.session.OverlaySettings
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import org.junit.jupiter.api.Test

class StayReadyTest {
    private val ready = OverlaySettings(autoLaunchOnBackground = true, stayReadyInForeground = true)

    @Test
    fun holdsTheWindowOnlyInTheForeground() {
        assertTrue(StayReady.holds(ready, foreground = true))
        assertFalse(StayReady.holds(ready, foreground = false))
    }

    @Test
    fun needsBothAutoLaunchAndStayReady() {
        assertFalse(StayReady.holds(ready.copy(autoLaunchOnBackground = false), foreground = true))
        assertFalse(StayReady.holds(ready.copy(stayReadyInForeground = false), foreground = true))
    }
}
