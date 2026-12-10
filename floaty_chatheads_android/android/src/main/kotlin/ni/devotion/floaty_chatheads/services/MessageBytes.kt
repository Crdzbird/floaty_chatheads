package ni.devotion.floaty_chatheads.services

import java.nio.ByteBuffer

/**
 * Helpers for relaying raw platform channel messages between engines.
 *
 * A buffer handed to a message handler or a reply is only valid during
 * that call and has its bytes between position and limit, while Flutter
 * sends the bytes before a buffer's position. A relayed message is
 * therefore copied into a new direct buffer whose position is at its end.
 */
internal object MessageBytes {
    /**
     * Copies the readable bytes of [source] into a new direct buffer that
     * is ready to send. [source] itself is left unchanged.
     */
    fun copyForSend(source: ByteBuffer?): ByteBuffer? {
        if (source == null) return null
        val view = source.duplicate()
        val copy = ByteBuffer.allocateDirect(view.remaining())
        copy.put(view)
        return copy
    }

    /** Returns a view over the bytes written to [sendable], ready to decode. */
    fun readView(sendable: ByteBuffer): ByteBuffer {
        val view = sendable.duplicate()
        view.flip()
        return view
    }
}
