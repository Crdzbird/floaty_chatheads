package ni.devotion.floaty_chatheads.services

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.StandardMessageCodec
import ni.devotion.floaty_chatheads.FloatyChatheadsPlugin
import ni.devotion.floaty_chatheads.generated.overlay.FloatyOverlayHostApi
import ni.devotion.floaty_chatheads.services.OverlayEngineCache.cachedEngine
import ni.devotion.floaty_chatheads.services.OverlayEngineCache.isRunning
import ni.devotion.floaty_chatheads.services.OverlayEngineCache.startEngine
import ni.devotion.floaty_chatheads.session.OverlaySession
import ni.devotion.floaty_chatheads.utils.Constants
import java.nio.ByteBuffer

/**
 * The messenger relay of one overlay service run between the main app
 * and the engine of [OverlayEngineCache]: adopting the engine, relaying
 * messages both ways, the ready and connection signals, and releasing
 * the engine on close.
 *
 * User messages are relayed as raw bytes: they are never decoded here.
 * Messages created natively are encoded with [StandardMessageCodec].
 */
internal class OverlayEngineManager(private val context: Context) {

    /** Sends natively created messages to the overlay. Never handles incoming ones. */
    var overlayMessenger: BasicMessageChannel<Any?>? = null
        private set

    /** Engine the relay handler of this manager is installed on. */
    var relayEngine: FlutterEngine? = null
        private set

    /** Whether the main app plugin is currently attached. */
    var mainAppConnected: Boolean = false
        private set

    /** Replies of messages forwarded to the current overlay engine. */
    private var overlayReplies = PendingReplies()

    /** True once the overlay proved it is listening and got the palette again. */
    private var paletteConfirmed = false

    /**
     * Creates (or reuses) the overlay Flutter engine for [entryPoint] and
     * sets up the messenger relay.
     */
    fun ensureEngine(entryPoint: String) {
        val library = OverlaySession.settings.entryPointLibrary
        if (cachedEngine() != null && !isRunning(entryPoint, library)) destroyEngine()
        adoptEngine(startEngine(context, entryPoint, library))
    }

    /** Relays through [engine] and sends it the palette. */
    fun adoptEngine(engine: FlutterEngine) {
        setupMessenger(engine)
        paletteConfirmed = false
        sendPalette()
    }

    /**
     * Sends the palette again the first time the overlay shows it is
     * listening, because the copy sent at engine start is dropped when
     * the overlay registers its message handler late.
     */
    private fun onOverlayAlive() {
        if (paletteConfirmed) return
        paletteConfirmed = true
        sendPalette()
    }

    /**
     * Forwards the raw main app [message] to the overlay and answers
     * [reply] exactly once: with the overlay's reply, or with null when
     * there is no overlay or its engine is destroyed before it answers.
     * [message] must be a direct buffer ready to send.
     */
    fun forwardToOverlay(message: ByteBuffer?, reply: (ByteBuffer?) -> Unit) {
        val engine = relayEngine
        if (engine == null) {
            reply(null)
            return
        }
        val replies = overlayReplies
        val id = replies.add { reply(it as ByteBuffer?) }
        try {
            engine.dartExecutor.binaryMessenger.send(Constants.MESSENGER_TAG, message) { answer ->
                val copy = MessageBytes.copyForSend(answer)
                if (!paletteConfirmed && replies === overlayReplies && isPong(copy)) {
                    onOverlayAlive()
                }
                replies.complete(id, copy)
            }
        } catch (_: Exception) {
            replies.complete(id, null)
        }
    }

    private fun isPong(answer: ByteBuffer?): Boolean {
        if (answer == null) return false
        return try {
            StandardMessageCodec.INSTANCE.decodeMessage(MessageBytes.readView(answer)) ==
                Constants.PONG
        } catch (_: Exception) {
            false
        }
    }

    private fun sendPalette() {
        OverlaySession.settings.theme.overlayPalette?.let { palette ->
            overlayMessenger?.send(SystemMessages.theme(palette))
        }
    }

    /**
     * Installs the raw overlay to main relay on [engine] and the channel
     * used to send native messages to it.
     */
    fun setupMessenger(engine: FlutterEngine) {
        OverlayEngineCache.cancelWarmExpiry()
        val messenger = engine.dartExecutor.binaryMessenger
        val channel = BasicMessageChannel<Any?>(
            messenger,
            Constants.MESSENGER_TAG,
            StandardMessageCodec.INSTANCE,
        )
        overlayMessenger = channel
        relayEngine = engine
        OverlayEngineCache.relayOwner = this
        messenger.setMessageHandler(Constants.MESSENGER_TAG) { message, reply ->
            OverlayEngineCache.listeningEngine = engine
            if (overlayMessenger === channel) onOverlayAlive()
            val plugin = FloatyChatheadsPlugin.activeInstance
            if (plugin != null && mainAppConnected) {
                plugin.forwardToMain(MessageBytes.copyForSend(message)) { reply.reply(it) }
            } else {
                reply.reply(null)
            }
        }
        if (OverlayEngineCache.listeningEngine === engine) announceReady()
    }

    /**
     * Releases this manager's relay and returns an action that finishes
     * the release; the action answers every reply still waiting on the
     * engine with null and only runs once. With a positive [keepWarmMs]
     * the engine stays cached and paused for that long so the same entry
     * point can be shown again at once; otherwise it is removed from the
     * cache now and destroyed by the action.
     */
    fun detachEngine(keepWarmMs: Long = 0L): () -> Unit {
        val relay = relayEngine
        overlayMessenger = null
        relayEngine = null
        paletteConfirmed = false
        val replies = overlayReplies
        overlayReplies = PendingReplies()

        val engine = cachedEngine()
        val warmEngine = if (keepWarmMs > 0) engine else null
        if (engine != null && warmEngine == null) {
            OverlayEngineCache.evict()
            if (OverlayEngineCache.relayOwner === this) OverlayEngineCache.relayOwner = null
        }
        var released = false
        return release@{
            if (released) return@release
            released = true
            replies.completeAll(null)
            if (warmEngine == null) {
                relay?.dartExecutor?.binaryMessenger?.setMessageHandler(Constants.MESSENGER_TAG, null)
                if (OverlayEngineCache.listeningEngine === engine) OverlayEngineCache.listeningEngine = null
                engine?.destroy()
                return@release
            }
            if (OverlayEngineCache.relayOwner !== this) return@release
            OverlayEngineCache.relayOwner = null
            if (cachedEngine() !== warmEngine) return@release
            val messenger = warmEngine.dartExecutor.binaryMessenger
            messenger.setMessageHandler(Constants.MESSENGER_TAG, null)
            FloatyOverlayHostApi.setUp(messenger, IdleOverlayHostApi)
            OverlayEngineCache.park(warmEngine, keepWarmMs)
        }
    }

    /** Destroys the overlay engine and cleans up the messenger. */
    fun destroyEngine() {
        detachEngine().invoke()
    }

    /** Returns the cached engine, if any. */
    fun cachedEngine(): FlutterEngine? = OverlayEngineCache.cachedEngine()

    /**
     * Tells the main app that the adopted engine's overlay already
     * listens, since it announced itself before this show began.
     */
    private fun announceReady() {
        try {
            FloatyChatheadsPlugin.activeInstance?.mainMessenger?.send(SystemMessages.ready())
        } catch (_: Exception) { }
    }

    /** Marks the main app as connected and re-establishes the relay. */
    fun onMainAppConnected() {
        mainAppConnected = true
        cachedEngine()?.let(::setupMessenger)
        overlayMessenger?.send(SystemMessages.connection(true))
    }

    /**
     * Sets up the relay (so main to overlay forwarding works) and marks the
     * main app as connected, but does NOT send the `connected:true`
     * signal to the overlay. The overlay will keep queueing actions
     * until [onMainAppConnected] is called later (e.g. from
     * `isChatHeadActive()`).
     */
    fun onMainAppRelay() {
        mainAppConnected = true
        cachedEngine()?.let(::setupMessenger)
    }

    /**
     * Marks the main app as disconnected. The relay then answers overlay
     * messages with null until the main app connects again.
     */
    fun onMainAppDisconnected() {
        mainAppConnected = false
        overlayMessenger?.send(SystemMessages.connection(false))
    }
}
