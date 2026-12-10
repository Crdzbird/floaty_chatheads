package ni.devotion.floaty_chatheads.services

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.FlutterEngineGroup
import io.flutter.embedding.engine.dart.DartExecutor
import ni.devotion.floaty_chatheads.FloatyChatheadsPlugin
import ni.devotion.floaty_chatheads.generated.overlay.FloatyOverlayHostApi
import ni.devotion.floaty_chatheads.utils.Constants
import ni.devotion.floaty_chatheads.utils.FloatyLog

/**
 * The process-wide overlay engine. Engines come from one
 * [FlutterEngineGroup] and live in [FlutterEngineCache], so they can be
 * started before the service exists ([startEngine], used by prewarm and
 * show) and outlive it for a while after close ([park]). Which
 * [OverlayEngineManager] relays through the cached engine is tracked in
 * [relayOwner].
 */
internal object OverlayEngineCache {
    /**
     * True while the overlay engine is being created. Plugins auto-register
     * on that engine synchronously; the main-app plugin uses this to skip
     * claiming the overlay attachment as its own.
     */
    @Volatile var creatingOverlayEngine = false

    /** Entry point key the cached engine was started with. */
    private var engineKey: String? = null

    /**
     * Engine whose overlay isolate has sent a message, so it is known
     * to listen. A show that adopts it announces it ready at once.
     */
    var listeningEngine: FlutterEngine? = null

    /** Engine group shared by every overlay engine of the process. */
    private var engineGroup: FlutterEngineGroup? = null

    /** Manager whose relay is installed on the cached engine, if any. */
    var relayOwner: OverlayEngineManager? = null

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

        FloatyLog.d { "startEngine: creating engine for '$entryPoint'" }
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

    /** Removes the cached engine from the cache without destroying it. */
    fun evict() {
        FlutterEngineCache.getInstance().remove(Constants.OVERLAY_ENGINE_CACHE_TAG)
        engineKey = null
    }

    private fun group(context: Context): FlutterEngineGroup =
        engineGroup ?: FlutterEngineGroup(context.applicationContext).also {
            engineGroup = it
        }

    private fun dropCachedEngine(engine: FlutterEngine) {
        cancelWarmExpiry()
        evict()
        if (relayOwner?.relayEngine === engine) relayOwner = null
        if (listeningEngine === engine) listeningEngine = null
        engine.destroy()
    }

    /**
     * Pauses [engine] and destroys it after [keepWarmMs] unless a
     * service adopts it again first.
     */
    fun park(engine: FlutterEngine, keepWarmMs: Long) {
        engine.lifecycleChannel.appIsPaused()
        cancelWarmExpiry()
        val expiry = Runnable {
            warmExpiry = null
            if (cachedEngine() !== engine || relayOwner != null) return@Runnable
            FloatyLog.d { "park: warm engine expired, destroying" }
            dropCachedEngine(engine)
        }
        warmExpiry = expiry
        mainHandler.postDelayed(expiry, keepWarmMs)
    }

    fun cancelWarmExpiry() {
        warmExpiry?.let { mainHandler.removeCallbacks(it) }
        warmExpiry = null
    }
}
