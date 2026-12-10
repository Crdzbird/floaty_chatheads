package ni.devotion.floaty_chatheads.services

import org.junit.jupiter.api.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals

class EngineKeysTest {

    @Test
    fun nullAndEmptyLibraryShareAKey() {
        assertEquals(EngineKeys.of("overlayMain", null), EngineKeys.of("overlayMain", ""))
    }

    @Test
    fun libraryAndEntryPointBothMatter() {
        assertNotEquals(EngineKeys.of("a", "package:x/x.dart"), EngineKeys.of("a", null))
        assertNotEquals(EngineKeys.of("a", null), EngineKeys.of("b", null))
    }
}
