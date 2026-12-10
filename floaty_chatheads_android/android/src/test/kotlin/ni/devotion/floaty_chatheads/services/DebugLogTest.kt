package ni.devotion.floaty_chatheads.services

import kotlin.test.assertEquals
import kotlin.test.assertTrue
import org.junit.jupiter.api.Test

class DebugLogTest {
    @Test
    fun nothingIsRecordedWhenDisabled() {
        val log = DebugLog({ false })
        log.record("onChatHeadTapped")
        assertTrue(log.snapshot().isEmpty())
    }

    @Test
    fun onlyTheLatestCallsAreKept() {
        var now = 0L
        val log = DebugLog({ true }, { now++ }, capacity = 2)
        log.record("a")
        log.record("b", mapOf("id" to "x"))
        log.record("c")
        val methods = log.snapshot().map { it["method"] }
        assertEquals(listOf("b", "c"), methods)
        assertEquals(mapOf("timestamp" to 1L, "method" to "b", "args" to mapOf("id" to "x")), log.snapshot().first())
    }
}
