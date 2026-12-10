package ni.devotion.floaty_chatheads.services

import kotlin.test.assertEquals
import org.junit.jupiter.api.Test

class SystemMessagesTest {
    @Test
    fun envelopesNameTheirKind() {
        assertEquals(mapOf("__floaty__" to "_floaty_ready", "_floaty_ready" to emptyMap<String, Any?>()), SystemMessages.ready())
        assertEquals(
            mapOf("__floaty__" to "_floaty_connection", "_floaty_connection" to mapOf("connected" to false)),
            SystemMessages.connection(false),
        )
        assertEquals(mapOf("__floaty__" to "_floaty_closed", "_floaty_closed" to mapOf("id" to "a")), SystemMessages.closed("a"))
        assertEquals(mapOf("__floaty__" to "_floaty_theme", "_floaty_theme" to mapOf("p" to 1)), SystemMessages.theme(mapOf("p" to 1)))
    }
}
