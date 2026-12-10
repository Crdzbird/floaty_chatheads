package ni.devotion.floaty_chatheads.services

import ni.devotion.floaty_chatheads.utils.Constants

/** The system envelopes the native side sends over the messenger channel. */
internal object SystemMessages {
    fun theme(palette: Map<String, Int>): Map<String, Any?> = envelope(Constants.THEME_PREFIX, palette)

    fun ready(): Map<String, Any?> = envelope(Constants.READY_PREFIX, emptyMap<String, Any?>())

    fun connection(connected: Boolean): Map<String, Any?> =
        envelope(Constants.CONNECTION_PREFIX, mapOf("connected" to connected))

    fun closed(id: String): Map<String, Any?> = envelope(Constants.CLOSED_PREFIX, mapOf("id" to id))

    private fun envelope(prefix: String, payload: Any?): Map<String, Any?> =
        mapOf(Constants.SYSTEM_ENVELOPE to prefix, prefix to payload)
}
