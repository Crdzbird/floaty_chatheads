package ni.devotion.floaty_chatheads.services

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.FlutterEngineGroup
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.StandardMessageCodec
import ni.devotion.floaty_chatheads.FloatyChatheadsPlugin
import ni.devotion.floaty_chatheads.generated.FloatyOverlayHostApi
import ni.devotion.floaty_chatheads.utils.Constants
import ni.devotion.floaty_chatheads.utils.OverlayConfig
import java.nio.ByteBuffer

/**
 * Manages the overlay Flutter engine lifecycle: creation, caching,
 * messenger relay, warm keep-alive and destruction.
 *
 * Engines come from one process-wide [FlutterEngineGroup] and live in
 * [FlutterEngineCache], so they can be started before the service exists
 * ([startEngine], used by prewarm and show) and outlive it for a while
 * after close ([detachEngine] with a keep-warm time). The relay state of
 * one service lives in an instance of this class.
 *
 * User messages are relayed as raw bytes: they are never decoded here.
 * Messages created natively are encoded with [StandardMessageCodec].
 */
internal class OverlayEngineManager(private val context: Context) {

    companion object {
        /** True while the overlay engine is being created. Plugins auto-register
         *  on that engine synchronously; the main-app plugin uses this to skip
         *  claiming the overlay attachment as its own. */
        @Volatile var creatingOverlayEngine = false

        /** Entry point key the cached engine was started with. */
        private var engineKey: String? = null

        /**
         * Engine whose overlay isolate has sent a message, so it is known
         * to listen. A show that adopts it announces it ready at once.
         */
        private var listeningEngine: FlutterEngine? = null

        /** Engine group shared by every overlay engine of the process. */
        private var engineGroup: FlutterEngineGroup? = null

        /** Manager whose relay is installed on the cached engine, if any. */
        private var relayOwner: OverlayEngineManager? = null

        private val mainHandler by lazy { Handler(Looper.getMainLooper()) }
        private var warmExpiry: Runnable? = null

        /** Returns the cached engine, if any. */
        fun cachedEngine(): FlutterEngine? =
            FlutterEngineCache.getInstance().get(Constants.OVERLAY_ENGINE_CACHE_TAG)

        /**
         * Forwards the new [engine]'s messages to the main app until a
         * service attaches its own relay, so the overlay's ready
         * announcement reaches the main app while the show is still
         * starting the service.
         */
        private fun relayToMainUntilShown(engine: FlutterEngine) {
            engine.dartExecutor.binaryMessenger.setMessageHandler(Constants.MESSENGER_TAG) { message, reply ->
                listeningEngine = engine
                val plugin = FloatyChatheadsPlugin.activeInstance
                if (plugin == null) {
                    reply.reply(null)
                } else {
                    plugin.forwardToMain(MessageBytes.copyForSend(message)) { reply.reply(it) }
                }
            }
        }

        /** True when the cached engine runs [entryPoint] from [library]. */
        fun isRunning(entryPoint: String, library: String?): Boolean =
            cachedEngine() != null && engineKey == EngineKeys.of(entryPoint, library)

        /**
         * Returns the cached engine for [entryPoint] in [library], starting
         * it when needed. A cached engine for another entry point is
         * destroyed first, so callers that relay through it must release
         * their relay before. Must run on the main thread.
         */
        fun startEngine(context: Context, entryPoint: String, library: String?): FlutterEngine {
            cancelWarmExpiry()
            val key = EngineKeys.of(entryPoint, library)
            val existing = cachedEngine()
            if (existing != null && engineKey == key) return existing
            if (existing != null) dropCachedEngine(existing)

            OverlayConfig.logD { "startEngine: creating engine for '$entryPoint'" }
            val bundlePath = FlutterInjector.instance().flutterLoader().findAppBundlePath()
            val dartEntrypoint = if (library.isNullOrEmpty()) {
                DartExecutor.DartEntrypoint(bundlePath, entryPoint)
            } else {
                DartExecutor.DartEntrypoint(bundlePath, library, entryPoint)
            }
            creatingOverlayEngine = true
            val engine = try {
                group(context).createAndRunEngine(context.applicationContext, dartEntrypoint)
            } finally {
                creatingOverlayEngine = false
            }
            FloatyOverlayHostApi.setUp(engine.dartExecutor.binaryMessenger, IdleOverlayHostApi)
            relayToMainUntilShown(engine)
            FlutterEngineCache.getInstance().put(Constants.OVERLAY_ENGINE_CACHE_TAG, engine)
            engineKey = key
            return engine
        }

        /**
         * Keeps a cached engine nobody relays through for [keepWarmMs], or
         * destroys it now when [keepWarmMs] is not positive. Used when a
         * show fails after its engine was started.
         */
        fun releaseIdleEngine(keepWarmMs: Long) {
            val engine = cachedEngine() ?: return
            if (relayOwner != null) return
            if (keepWarmMs > 0) {
                park(engine, keepWarmMs)
                return
            }
            dropCachedEngine(engine)
        }

        private fun group(context: Context): FlutterEngineGroup =
            engineGroup ?: FlutterEngineGroup(context.applicationContext).also {
                engineGroup = it
            }

        private fun dropCachedEngine(engine: FlutterEngine) {
            cancelWarmExpiry()
            FlutterEngineCache.getInstance().remove(Constants.OVERLAY_ENGINE_CACHE_TAG)
            engineKey = null
            if (relayOwner?.relayEngine === engine) relayOwner = null
            if (listeningEngine === engine) listeningEngine = null
            engine.destroy()
        }

        /**
         * Pauses [engine] and destroys it after [keepWarmMs] unless a
         * service adopts it again first.
         */
        private fun park(engine: FlutterEngine, keepWarmMs: Long) {
            engine.lifecycleChannel.appIsPaused()
            cancelWarmExpiry()
            val expiry = Runnable {
                warmExpiry = null
                if (cachedEngine() !== engine || relayOwner != null) return@Runnable
                OverlayConfig.logD { "park: warm engine expired, destroying" }
                dropCachedEngine(engine)
            }
            warmExpiry = expiry
            mainHandler.postDelayed(expiry, keepWarmMs)
        }

        private fun cancelWarmExpiry() {
            warmExpiry?.let { mainHandler.removeCallbacks(it) }
            warmExpiry = null
        }
    }

    /** Sends natively created messages to the overlay. Never handles incoming ones. */
    var overlayMessenger: BasicMessageChannel<Any?>? = null
        private set

    /** Engine the relay handler of this manager is installed on. */
    private var relayEngine: FlutterEngine? = null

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
        val library = OverlayConfig.entryPointLibrary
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
     * Installs the raw overlay to main relay on [engine] and the channel
     * used to send native messages to it.
     */
    fun setupMessenger(engine: FlutterEngine) {
        cancelWarmExpiry()
        val messenger = engine.dartExecutor.binaryMessenger
        val channel = BasicMessageChannel<Any?>(
            messenger,
            Constants.MESSENGER_TAG,
            StandardMessageCodec.INSTANCE,
        )
        overlayMessenger = channel
        relayEngine = engine
        relayOwner = this
        messenger.setMessageHandler(Constants.MESSENGER_TAG) { message, reply ->
            listeningEngine = engine
            if (overlayMessenger === channel) onOverlayAlive()
            val plugin = FloatyChatheadsPlugin.activeInstance
            if (plugin != null && mainAppConnected) {
                plugin.forwardToMain(MessageBytes.copyForSend(message)) { reply.reply(it) }
            } else {
                reply.reply(null)
            }
        }
        if (listeningEngine === engine) announceReady()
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
            FlutterEngineCache.getInstance().remove(Constants.OVERLAY_ENGINE_CACHE_TAG)
            engineKey = null
            if (relayOwner === this) relayOwner = null
        }
        var released = false
        return release@{
            if (released) return@release
            released = true
            replies.completeAll(null)
            if (warmEngine == null) {
                relay?.dartExecutor?.binaryMessenger?.setMessageHandler(Constants.MESSENGER_TAG, null)
                if (listeningEngine === engine) listeningEngine = null
                engine?.destroy()
                return@release
            }
            if (relayOwner !== this) return@release
            relayOwner = null
            if (cachedEngine() !== warmEngine) return@release
            val messenger = warmEngine.dartExecutor.binaryMessenger
            messenger.setMessageHandler(Constants.MESSENGER_TAG, null)
            FloatyOverlayHostApi.setUp(messenger, IdleOverlayHostApi)
            park(warmEngine, keepWarmMs)
        }
    }

    /** Destroys the overlay engine and cleans up the messenger. */
    fun destroyEngine() {
        detachEngine().invoke()
    }

    /** Returns the cached engine, if any. */
    fun cachedEngine(): FlutterEngine? = Companion.cachedEngine()

    /**
     * Tells the main app that the adopted engine's overlay already
     * listens, since it announced itself before this show began.
     */
    private fun announceReady() {
        try {
            FloatyChatheadsPlugin.activeInstance?.mainMessenger?.send(
                mapOf(
                    Constants.SYSTEM_ENVELOPE to Constants.READY_PREFIX,
                    Constants.READY_PREFIX to emptyMap<String, Any?>(),
                ),
            )
        } catch (_: Exception) { }
    }

    /** Marks the main app as connected and re-establishes the relay. */
    fun onMainAppConnected() {
        mainAppConnected = true
        cachedEngine()?.let(::setupMessenger)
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
        cachedEngine()?.let(::setupMessenger)
    }

    /**
     * Marks the main app as disconnected. The relay then answers overlay
     * messages with null until the main app connects again.
     */
    fun onMainAppDisconnected() {
        mainAppConnected = false
        overlayMessenger?.send(
            mapOf(
                Constants.SYSTEM_ENVELOPE to Constants.CONNECTION_PREFIX,
                Constants.CONNECTION_PREFIX to mapOf("connected" to false),
            ),
        )
    }
}
