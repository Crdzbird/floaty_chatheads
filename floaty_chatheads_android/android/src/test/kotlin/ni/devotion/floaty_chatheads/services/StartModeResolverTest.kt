package ni.devotion.floaty_chatheads.services

import kotlin.test.assertEquals
import org.junit.jupiter.api.Test

class StartModeResolverTest {
    @Test
    fun aCachedEngineIsAlwaysReused() {
        assertEquals(StartMode.ReuseExistingEngine, StartModeResolver.resolve(true, false, null, false))
        assertEquals(StartMode.ReuseExistingEngine, StartModeResolver.resolve(true, true, "main", true))
    }

    @Test
    fun anActivePluginStartsFromTheSavedEntryPoint() {
        assertEquals(StartMode.StartForActivePlugin("overlay"), StartModeResolver.resolve(false, true, "overlay", false))
        assertEquals(StartMode.NoSavedConfig, StartModeResolver.resolve(false, true, null, true))
    }

    @Test
    fun liveSettingsAreNotReplacedByTheSavedOnes() {
        assertEquals(StartMode.StartFromExistingConfig("overlay"), StartModeResolver.resolve(false, false, "overlay", true))
        assertEquals(StartMode.NoSavedConfig, StartModeResolver.resolve(false, false, null, true))
    }

    @Test
    fun aColdStartRestoresTheSavedSettings() {
        assertEquals(StartMode.RestoreAfterDeath, StartModeResolver.resolve(false, false, "overlay", false))
        assertEquals(StartMode.RestoreAfterDeath, StartModeResolver.resolve(false, false, null, false))
    }
}
