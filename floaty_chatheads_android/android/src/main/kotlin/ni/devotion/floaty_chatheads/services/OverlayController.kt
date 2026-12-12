package ni.devotion.floaty_chatheads.services

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.view.WindowManager
import io.flutter.embedding.engine.FlutterEngine
import ni.devotion.floaty_chatheads.FloatyChatheadsPlugin
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeads
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadsHost
import ni.devotion.floaty_chatheads.floating_chathead.WindowManagerHelper
import ni.devotion.floaty_chatheads.generated.overlay.FloatyOverlayHostApi
import ni.devotion.floaty_chatheads.plugin.StayReady
import ni.devotion.floaty_chatheads.session.OverlayIcons
import ni.devotion.floaty_chatheads.session.OverlaySession
import ni.devotion.floaty_chatheads.session.OverlaySettings
import ni.devotion.floaty_chatheads.utils.Constants
import ni.devotion.floaty_chatheads.utils.ContentSizeResolver
import ni.devotion.floaty_chatheads.utils.FloatyLog
import java.nio.ByteBuffer

/**
 * Runs the overlay of one [FloatyOverlayService] run: picks and wires the
 * overlay engine, adds and removes the overlay windows, and closes the
 * overlay. [stopService] stops the foreground service; everything else
 * lives here, so the service only owns its notification.
 */
internal class OverlayController(
    private val context: Context,
    private val stopService: () -> Unit,
) : ChatHeadsHost {
    val engine = OverlayEngineManager(context)
    val events = OverlayEvents(DebugLog({ OverlaySession.settings.debugMode }))
    private val persistence = ConfigPersistence(context)
    private val hostApi = OverlayHostApiImpl(this)
    private val closer = OverlayCloser(engine, events)

    override var windowManager: WindowManager? = null
        private set

    var chatHeads: ChatHeads? = null
        private set

    /** True once [closeWindow] stopped the service, so a second close is a no-op. */
    private var stopped = false

    override val settings: OverlaySettings get() = OverlaySession.settings

    override val icons: OverlayIcons get() = OverlaySession.icons

    /** Wires the engine the new service starts with, see [StartModeResolver]. */
    fun start() {
        val mode = StartModeResolver.resolve(
            hasCachedEngine = engine.cachedEngine() != null,
            pluginActive = FloatyChatheadsPlugin.activeInstance != null,
            savedEntryPoint = persistence.readEntryPoint(),
            settingsPopulated = settings.contentWidth != null || settings.contentHeight != null,
        )
        FloatyLog.d { "start() mode=$mode" }
        when (mode) {
            is StartMode.ReuseExistingEngine -> engine.cachedEngine()?.let(::reuse)
            is StartMode.StartForActivePlugin -> {
                startEngine(mode.entryPoint)
                engine.onMainAppConnected()
            }
            is StartMode.StartFromExistingConfig -> startEngine(mode.entryPoint)
            is StartMode.RestoreAfterDeath -> restore()
            is StartMode.NoSavedConfig -> FloatyLog.w { "start() no saved config, cannot restore overlay" }
        }
    }

    private fun reuse(cached: FlutterEngine) {
        attachPigeon(cached)
        engine.adoptEngine(cached)
        val plugin = FloatyChatheadsPlugin.activeInstance ?: return
        if (plugin.pluginSetupInProgress) return engine.onMainAppRelay()
        engine.onMainAppConnected()
    }

    private fun restore() {
        val saved = persistence.restore(settings)
        if (saved == null) return FloatyLog.w { "start() no saved config, cannot restore overlay" }
        OverlaySession.settings = saved.settings
        startEngine(saved.entryPoint)
    }

    private fun startEngine(entryPoint: String) {
        engine.ensureEngine(entryPoint)
        engine.cachedEngine()?.let(::attachPigeon)
    }

    private fun attachPigeon(target: FlutterEngine) {
        FloatyOverlayHostApi.setUp(target.dartExecutor, hostApi)
        events.attach(target.dartExecutor)
    }

    /** Handles a start command; returns false when the service should stop. */
    fun onStartCommand(intent: Intent?): Boolean {
        val pluginBusy = FloatyChatheadsPlugin.activeInstance?.pluginSetupInProgress == true
        if (chatHeads != null || pluginBusy) {
            FloatyLog.d { "onStartCommand() skipping createWindow(). pluginBusy=$pluginBusy" }
            return true
        }
        if (engine.cachedEngine() == null) startEngineFromIntent(intent)
        if (engine.cachedEngine() == null) {
            FloatyLog.w { "onStartCommand() no saved config or entry point, stopping" }
            return false
        }
        if (StayReady.holdsNow(settings)) return true
        try {
            createWindow()
        } catch (e: Exception) {
            FloatyLog.e { "onStartCommand() createWindow failed: $e" }
            return false
        }
        return true
    }

    /** Starts the engine from the entry point the plugin put in the service [intent]. */
    private fun startEngineFromIntent(intent: Intent?) {
        val entryPoint = intent?.getStringExtra(Constants.EXTRA_ENTRY_POINT) ?: return
        if (intent.hasExtra(Constants.EXTRA_ENTRY_POINT_LIBRARY)) {
            val library = intent.getStringExtra(Constants.EXTRA_ENTRY_POINT_LIBRARY)
            OverlaySession.settings = settings.copy(entryPointLibrary = library)
        }
        try {
            startEngine(entryPoint)
        } catch (e: Exception) {
            FloatyLog.e { "startEngineFromIntent() failed: $e" }
            return
        }
        persistence.persist(entryPoint, settings)
        if (FloatyChatheadsPlugin.activeInstance != null) engine.onMainAppConnected()
    }

    fun createWindow() {
        OverlaySession.controller = this
        windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        val heads = ChatHeads(context, this)
        chatHeads = heads
        heads.add(id = "default")
        val cached = engine.cachedEngine()
        if (cached == null) {
            FloatyLog.e { "createWindow() ENGINE IS NULL, overlay will not render!" }
        } else {
            attachPigeon(cached)
            heads.content.attachEngine(cached)
        }
        val width = settings.contentWidth
        val height = settings.contentHeight
        if (width != null || height != null) applyContentSize(width, height)
        FloatyLog.d { "createWindow() done. size=${width}x$height, engine=$cached" }
    }

    fun addChatHead(id: String, icon: Bitmap?, label: String? = null) {
        chatHeads?.add(id = id, icon = icon, label = label)
    }

    fun removeChatHead(id: String) {
        chatHeads?.remove(id)
    }

    /**
     * Removes the overlay window. When [stopService] is true the main app
     * is notified that the chathead was dismissed, the foreground service
     * is stopped and the engine is released by [OverlayCloser], kept warm
     * while the main app is attached. The saved config is cleared unless
     * [keepConfig] is true. When [stopService] is false only the Pigeon
     * bindings are released so the caller can recreate the window, and no
     * closed event is sent. Safe to call repeatedly.
     */
    fun closeWindow(stopService: Boolean, keepConfig: Boolean = false) {
        FloatyLog.d { "closeWindow(stopService=$stopService) called. chatHeads=$chatHeads" }
        val closedId = removeWindows()
        if (!stopService) {
            engine.cachedEngine()?.let {
                FloatyOverlayHostApi.setUp(it.dartExecutor, IdleOverlayHostApi)
            }
            return
        }
        if (stopped) return
        val plugin = FloatyChatheadsPlugin.activeInstance
        try {
            plugin?.mainMessenger?.send(SystemMessages.closed(closedId))
        } catch (_: Exception) { }
        val keepWarmMs = if (plugin != null) settings.keepEngineWarmMs else 0L
        stopAndRelease(closedId, keepConfig, keepWarmMs)
    }

    /** Stops the service after a failed show without telling the main app that it closed. */
    fun abortShow() {
        val closedId = removeWindows()
        if (stopped) return
        stopAndRelease(closedId, keepConfig = false, keepWarmMs = 0L)
    }

    /** Removes the overlay windows, if any, and returns the id of the top bubble. */
    private fun removeWindows(): String {
        val heads = chatHeads
        val closedId = heads?.topChatHead?.id ?: "default"
        heads?.content?.detachEngine()
        heads?.cleanup()
        val wm = windowManager
        if (heads != null && wm != null) {
            heads.removeAllViews()
            try {
                wm.removeView(heads)
            } catch (_: Exception) { }
        }
        chatHeads = null
        windowManager = null
        return closedId
    }

    private fun stopAndRelease(closedId: String, keepConfig: Boolean, keepWarmMs: Long) {
        stopped = true
        if (!keepConfig) persistence.clear()
        stopService()
        if (OverlaySession.controller === this) OverlaySession.controller = null
        closer.releaseEngine(closedId, keepWarmMs)
    }

    fun resizeContent(width: Int, height: Int) {
        OverlaySession.settings = settings.copy(contentWidth = width, contentHeight = height)
        applyContentSize(width, height)
    }

    /** Sizes the content panel from Dart content sizes; half-screen values follow the screen. */
    private fun applyContentSize(width: Int?, height: Int?) {
        val screen = WindowManagerHelper.getScreenSize(windowManager)
        val dp = { value: Int -> WindowManagerHelper.dpToPx(value.toFloat()) }
        chatHeads?.content?.setContentSize(
            ContentSizeResolver.resolve(width, screen.widthPixels, dp),
            ContentSizeResolver.resolve(height, screen.heightPixels, dp),
        )
    }

    /** Re-applies half-screen sizes and re-places the bubbles after a rotation or resize. */
    fun onConfigurationChanged() {
        val heads = chatHeads ?: return
        val width = settings.contentWidth
        val height = settings.contentHeight
        val half = ContentSizeResolver.HALF_SCREEN
        if (width == half || height == half) applyContentSize(width, height)
        heads.onScreenChanged()
    }

    /**
     * Runs the teardown of [closeWindow] when the service is destroyed
     * without being closed first. Windows already removed and an engine
     * already released are skipped, and the shared engine is left alone
     * when another service run owns the session.
     */
    fun onServiceDestroyed() {
        removeWindows()
        if (OverlaySession.controller !== this) return
        OverlaySession.controller = null
        OverlaySession.serviceRunning = false
        if (stopped) return
        stopped = true
        events.detach()
        try {
            engine.destroyEngine()
        } catch (_: Exception) { }
    }

    fun ensureOverlayEngine(entryPoint: String) = engine.ensureEngine(entryPoint)

    fun persistConfig(entryPoint: String) = persistence.persist(entryPoint, settings)

    /** Forwards a raw main app message to the overlay; [reply] is answered exactly once. */
    fun forwardToOverlay(message: ByteBuffer?, reply: (ByteBuffer?) -> Unit) =
        engine.forwardToOverlay(message, reply)

    fun onMainAppConnected() = engine.onMainAppConnected()

    /** Wires the relay without sending `connected:true`, see [OverlayEngineManager.onMainAppRelay]. */
    fun onMainAppRelay() = engine.onMainAppRelay()

    fun onMainAppDisconnected() {
        engine.onMainAppDisconnected()
        if (settings.persistOnAppClose) return
        closeWindow(true)
        OverlaySession.serviceRunning = false
    }

    override fun onChatHeadTapped(id: String) = events.tapped(id)

    override fun onChatHeadExpanded(id: String) = events.expanded(id)

    override fun onChatHeadCollapsed(id: String) = events.collapsed(id)

    override fun onChatHeadDragStart(id: String, x: Double, y: Double) = events.dragStart(id, x, y)

    override fun onChatHeadDragEnd(id: String, x: Double, y: Double) = events.dragEnd(id, x, y)

    override fun onAllChatHeadsClosed() = closeWindow(true)
}
