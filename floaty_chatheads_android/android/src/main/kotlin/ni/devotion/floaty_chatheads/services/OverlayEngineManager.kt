package ni.devotion.floaty_chatheads.services

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.FlutterEngineGroup
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.JSONMessageCodec
import ni.devotion.floaty_chatheads.FloatyChatheadsPlugin
import ni.devotion.floaty_chatheads.utils.Constants
import ni.devotion.floaty_chatheads.utils.OverlayConfig

/**
 * Manages the overlay Flutter engine lifecycle: creation, caching,
 * messenger setup, and destruction.
 */
internal class OverlayEngineManager(private val context: Context) {

    companion object {
        /** True while the overlay engine is being created. Plugins auto-register
         *  on that engine synchronously; the main-app plugin uses this to skip
         *  claiming the overlay attachment as its own. */
        @Volatile var creatingOverlayEngine = false

        /** Library and function the cached engine was started with. Lives
         *  next to the process-wide engine cache, not the service instance. */
        private var engineKey: String? = null
    }

    /** The overlay-side messenger for main and overlay communication. */
    var overlayMessenger: BasicMessageChannel<Any?>? = null
        private set

    /** Whether the main app plugin is currently attached. */
    var mainAppConnected: Boolean = false
        private set

    /** Replies of messages forwarded to the current overlay engine. */
    private var overlayReplies = PendingReplies()

    /** True once the overlay proved it is listening and got the palette again. */
    private var paletteConfirmed = false

    /**
     * Creates (or reuses) the overlay Flutter engine and sets up the
     * messenger relay.
     */
    fun ensureEngine(entryPoint: String) {
        val key = "${OverlayConfig.entryPointLibrary.orEmpty()}#$entryPoint"
        val existing = FlutterEngineCache.getInstance()
            .get(Constants.OVERLAY_ENGINE_CACHE_TAG)
        if (existing != null && engineKey == key) {
            setupMessenger(existing)
            paletteConfirmed = false
            sendPalette()
            return
        }
        if (existing != null) destroyEngine()

        OverlayConfig.logD("ensureEngine: creating engine for '$entryPoint'")
        val engineGroup = FlutterEngineGroup(context)
        val bundlePath = FlutterInjector.instance().flutterLoader().findAppBundlePath()
        val library = OverlayConfig.entryPointLibrary
        val dartEntrypoint = if (library.isNullOrEmpty()) {
            DartExecutor.DartEntrypoint(bundlePath, entryPoint)
        } else {
            DartExecutor.DartEntrypoint(bundlePath, library, entryPoint)
        }
        creatingOverlayEngine = true
        val engine = try {
            engineGroup.createAndRunEngine(context, dartEntrypoint)
        } finally {
            creatingOverlayEngine = false
        }
        FlutterEngineCache.getInstance()
            .put(Constants.OVERLAY_ENGINE_CACHE_TAG, engine)
        engineKey = key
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
     * Forwards a main app [message] to the overlay and answers [reply]
     * exactly once: with the overlay's reply, or with null when there is
     * no overlay or its engine is destroyed before it answers.
     */
    fun forwardToOverlay(message: Any?, reply: (Any?) -> Unit) {
        val messenger = overlayMessenger
        if (messenger == null) {
            reply(null)
            return
        }
        val replies = overlayReplies
        val id = replies.add(reply)
        try {
            messenger.send(message) { answer ->
                if (answer == Constants.PONG && replies === overlayReplies) onOverlayAlive()
                replies.complete(id, answer)
            }
        } catch (_: Exception) {
            replies.complete(id, null)
        }
    }

    private fun sendPalette() {
        OverlayConfig.overlayPalette?.let { palette ->
            overlayMessenger?.send(
                mapOf(
                    Constants.SYSTEM_ENVELOPE to Constants.THEME_PREFIX,
                    Constants.THEME_PREFIX to palette,
                ),
            )
        }
    }

    /**
     * Sets up the overlay-side BasicMessageChannel and relay.
     */
    fun setupMessenger(engine: FlutterEngine) {
        val channel = BasicMessageChannel<Any?>(
            engine.dartExecutor,
            Constants.MESSENGER_TAG,
            JSONMessageCodec.INSTANCE,
        )
        overlayMessenger = channel
        channel.setMessageHandler { message, reply ->
            if (overlayMessenger === channel) onOverlayAlive()
            val plugin = FloatyChatheadsPlugin.activeInstance
            if (plugin != null && mainAppConnected) {
                plugin.forwardToMain(message) { reply.reply(it) }
            } else {
                reply.reply(null)
            }
        }
    }

    /**
     * Removes the overlay engine from the cache so nothing reuses it and
     * returns an action that destroys it. The action answers every reply
     * still waiting on that engine with null and only runs once.
     */
    fun detachEngine(): () -> Unit {
        val messenger = overlayMessenger
        overlayMessenger = null
        engineKey = null
        paletteConfirmed = false
        val replies = overlayReplies
        overlayReplies = PendingReplies()

        val engine = cachedEngine()
        if (engine != null) {
            FlutterEngineCache.getInstance()
                .remove(Constants.OVERLAY_ENGINE_CACHE_TAG)
        }
        var released = false
        return {
            if (!released) {
                released = true
                messenger?.setMessageHandler(null)
                replies.completeAll(null)
                engine?.destroy()
            }
        }
    }

    /** Destroys the overlay engine and cleans up the messenger. */
    fun destroyEngine() {
        detachEngine().invoke()
    }

    /** Returns the cached engine, if any. */
    fun cachedEngine(): FlutterEngine? =
        FlutterEngineCache.getInstance().get(Constants.OVERLAY_ENGINE_CACHE_TAG)

    /** Marks the main app as connected and re-establishes the relay. */
    fun onMainAppConnected() {
        mainAppConnected = true
        val engine = cachedEngine()
        if (engine != null) {
            setupMessenger(engine)
        }
        overlayMessenger?.send(
            mapOf(
                Constants.SYSTEM_ENVELOPE to Constants.CONNECTION_PREFIX,
                Constants.CONNECTION_PREFIX to mapOf("connected" to true),
            ),
        )
    }

    /**
     * Sets up the relay (so main to overlay forwarding works) and marks the
     * main app as connected, but does NOT send the `connected:true`
     * signal to the overlay.  The overlay will keep queueing actions
     * until [onMainAppConnected] is called later (e.g. from
     * `isChatHeadActive()`).
     */
    fun onMainAppRelay() {
        mainAppConnected = true
        val engine = cachedEngine()
        if (engine != null) {
            setupMessenger(engine)
        }
    }

    /** Marks the main app as disconnected. */
    fun onMainAppDisconnected() {
        mainAppConnected = false
        overlayMessenger?.send(
            mapOf(
                Constants.SYSTEM_ENVELOPE to Constants.CONNECTION_PREFIX,
                Constants.CONNECTION_PREFIX to mapOf("connected" to false),
            ),
        )
        val engine = cachedEngine()
        if (engine != null) {
            overlayMessenger?.setMessageHandler { _, reply ->
                reply.reply(null)
            }
        }
    }
}
