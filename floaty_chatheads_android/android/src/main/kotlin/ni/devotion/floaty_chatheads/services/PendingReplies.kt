package ni.devotion.floaty_chatheads.services

/**
 * Tracks the replies of messages relayed between the main and overlay
 * engines so that each reply is answered exactly once, even when the
 * engine that should answer is destroyed or detached first.
 */
internal class PendingReplies {
    private val pending = LinkedHashMap<Long, (Any?) -> Unit>()
    private var nextId = 0L

    /** Number of replies still waiting for an answer. */
    val size: Int
        get() = synchronized(pending) { pending.size }

    /** Stores [reply] and returns the id that completes it. */
    fun add(reply: (Any?) -> Unit): Long = synchronized(pending) {
        val id = nextId++
        pending[id] = reply
        id
    }

    /**
     * Answers the reply stored under [id] with [value]. Does nothing when
     * that reply was already answered.
     */
    fun complete(id: Long, value: Any?) {
        val reply = synchronized(pending) { pending.remove(id) } ?: return
        reply(value)
    }

    /** Answers every stored reply with [value] and forgets them. */
    fun completeAll(value: Any?) {
        val replies = synchronized(pending) {
            val snapshot = pending.values.toList()
            pending.clear()
            snapshot
        }
        replies.forEach { reply ->
            try {
                reply(value)
            } catch (_: Exception) {
            }
        }
    }
}
