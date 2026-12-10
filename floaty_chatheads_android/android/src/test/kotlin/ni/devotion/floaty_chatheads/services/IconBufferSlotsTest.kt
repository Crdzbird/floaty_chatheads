package ni.devotion.floaty_chatheads.services

import org.junit.jupiter.api.Test
import kotlin.test.assertSame

class IconBufferSlotsTest {

    private val a = StringBuilder("a")
    private val b = StringBuilder("b")
    private val c = StringBuilder("c")
    private val buffers = listOf(a, b, c)

    @Test
    fun skipsTheShownAndQueuedBuffers() {
        assertSame(c, IconBufferSlots.firstFree(buffers, shown = a, queued = b))
        assertSame(a, IconBufferSlots.firstFree(buffers, shown = c, queued = b))
    }

    @Test
    fun takesTheFirstBufferWhenNothingIsShown() {
        assertSame(a, IconBufferSlots.firstFree(buffers, shown = null, queued = null))
    }

    @Test
    fun comparesByIdentity() {
        val equalToA = StringBuilder("a")
        assertSame(a, IconBufferSlots.firstFree(buffers, shown = equalToA, queued = null))
    }
}
