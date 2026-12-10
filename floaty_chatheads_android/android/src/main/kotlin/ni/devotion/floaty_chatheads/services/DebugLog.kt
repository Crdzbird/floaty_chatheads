package ni.devotion.floaty_chatheads.services

/**
 * The last [capacity] calls made to the overlay, kept for the debug
 * inspector. [record] does nothing unless [enabled] returns true.
 */
internal class DebugLog(
    private val enabled: () -> Boolean,
    private val clock: () -> Long = System::currentTimeMillis,
    private val capacity: Int = DEFAULT_CAPACITY,
) {
    private companion object {
        const val DEFAULT_CAPACITY = 50
    }

    private val entries = ArrayDeque<Map<String, Any?>>(capacity)

    fun record(method: String, args: Map<String, Any?> = emptyMap()) {
        if (!enabled()) return
        val entry = mapOf("timestamp" to clock(), "method" to method, "args" to args)
        synchronized(entries) {
            if (entries.size >= capacity) entries.removeFirst()
            entries.addLast(entry)
        }
    }

    /** The recorded calls, oldest first. */
    fun snapshot(): List<Map<String, Any?>> = synchronized(entries) { entries.toList() }
}
