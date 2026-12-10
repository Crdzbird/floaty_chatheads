package ni.devotion.floaty_chatheads.services

import org.junit.jupiter.api.Test
import kotlin.test.assertEquals

class PendingRepliesTest {

    @Test
    fun completeAnswersOnlyOnce() {
        val replies = PendingReplies()
        val answers = mutableListOf<Any?>()
        val id = replies.add { answers.add(it) }

        replies.complete(id, "first")
        replies.complete(id, "second")

        assertEquals(listOf<Any?>("first"), answers)
        assertEquals(0, replies.size)
    }

    @Test
    fun completeAllAnswersEveryPendingReply() {
        val replies = PendingReplies()
        val answers = mutableListOf<Any?>()
        replies.add { answers.add("a" to it) }
        replies.add { answers.add("b" to it) }

        replies.completeAll(null)

        assertEquals(listOf<Any?>("a" to null, "b" to null), answers)
        assertEquals(0, replies.size)
    }

    @Test
    fun lateAnswerAfterCompleteAllIsIgnored() {
        val replies = PendingReplies()
        val answers = mutableListOf<Any?>()
        val id = replies.add { answers.add(it) }

        replies.completeAll(null)
        replies.complete(id, "late")
        replies.completeAll(null)

        assertEquals(listOf<Any?>(null), answers)
    }

    @Test
    fun completeAllKeepsGoingWhenAReplyThrows() {
        val replies = PendingReplies()
        val answers = mutableListOf<Any?>()
        replies.add { throw IllegalStateException("detached") }
        replies.add { answers.add(it) }

        replies.completeAll(null)

        assertEquals(listOf<Any?>(null), answers)
    }
}
