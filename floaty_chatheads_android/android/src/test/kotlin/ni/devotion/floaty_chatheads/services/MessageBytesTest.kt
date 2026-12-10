package ni.devotion.floaty_chatheads.services

import org.junit.jupiter.api.Test
import java.nio.ByteBuffer
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class MessageBytesTest {

    private fun incoming(vararg bytes: Int): ByteBuffer {
        val buffer = ByteBuffer.allocateDirect(bytes.size)
        bytes.forEach { buffer.put(it.toByte()) }
        buffer.flip()
        return buffer
    }

    @Test
    fun copyIsDirectWithPositionAtTheEnd() {
        val copy = MessageBytes.copyForSend(incoming(1, 2, 3))!!

        assertTrue(copy.isDirect)
        assertEquals(3, copy.position())
    }

    @Test
    fun copyKeepsTheBytesAndLeavesTheSourceUnchanged() {
        val source = incoming(7, 8, 9)
        val copy = MessageBytes.copyForSend(source)!!
        source.put(0, 0)

        val view = MessageBytes.readView(copy)
        assertEquals(listOf<Byte>(7, 8, 9), List(view.remaining()) { view.get() })
        assertEquals(0, source.position())
        assertEquals(3, source.limit())
    }

    @Test
    fun copyOnlyTakesTheReadableRange() {
        val source = incoming(1, 2, 3, 4)
        source.position(1)
        source.limit(3)

        val view = MessageBytes.readView(MessageBytes.copyForSend(source)!!)

        assertEquals(listOf<Byte>(2, 3), List(view.remaining()) { view.get() })
    }

    @Test
    fun copyOfAnEmptyMessageIsEmpty() {
        val copy = MessageBytes.copyForSend(incoming())!!

        assertEquals(0, copy.position())
    }

    @Test
    fun copyOfNullIsNull() {
        assertNull(MessageBytes.copyForSend(null))
    }
}
