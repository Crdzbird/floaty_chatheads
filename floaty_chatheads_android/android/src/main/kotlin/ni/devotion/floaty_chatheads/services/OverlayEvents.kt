package ni.devotion.floaty_chatheads.services

import io.flutter.plugin.common.BinaryMessenger
import ni.devotion.floaty_chatheads.generated.overlay.FloatyOverlayFlutterApi

/**
 * Sends chathead events to the overlay's Dart side and records them in
 * [log]. Events are dropped while no overlay engine is attached.
 */
internal class OverlayEvents(val log: DebugLog) {
    private var api: FloatyOverlayFlutterApi? = null

    fun attach(messenger: BinaryMessenger) {
        api = FloatyOverlayFlutterApi(messenger)
    }

    /** Detaches and returns the current API, so a last event can still be sent. */
    fun detach(): FloatyOverlayFlutterApi? {
        val current = api
        api = null
        return current
    }

    fun tapped(id: String) = send("onChatHeadTapped", mapOf("id" to id)) {
        onChatHeadTapped(id) { }
    }

    fun expanded(id: String) = send("onChatHeadExpanded", mapOf("id" to id)) {
        onChatHeadExpanded(id) { }
    }

    fun collapsed(id: String) = send("onChatHeadCollapsed", mapOf("id" to id)) {
        onChatHeadCollapsed(id) { }
    }

    fun dragStart(id: String, x: Double, y: Double) =
        send("onChatHeadDragStart", mapOf("id" to id, "x" to x, "y" to y)) {
            onChatHeadDragStart(id, x, y) { }
        }

    fun dragEnd(id: String, x: Double, y: Double) =
        send("onChatHeadDragEnd", mapOf("id" to id, "x" to x, "y" to y)) {
            onChatHeadDragEnd(id, x, y) { }
        }

    private inline fun send(
        method: String,
        args: Map<String, Any?>,
        call: FloatyOverlayFlutterApi.() -> Unit,
    ) {
        log.record(method, args)
        try {
            api?.call()
        } catch (_: Exception) { }
    }
}
