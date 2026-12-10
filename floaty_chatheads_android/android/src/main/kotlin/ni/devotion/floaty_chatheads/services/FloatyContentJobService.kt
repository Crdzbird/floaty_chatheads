package ni.devotion.floaty_chatheads.services

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.view.ViewGroup
import android.view.WindowManager
import androidx.core.app.NotificationCompat
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.BasicMessageChannel
import ni.devotion.floaty_chatheads.FloatyChatheadsPlugin
import ni.devotion.floaty_chatheads.R
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeads
import ni.devotion.floaty_chatheads.floating_chathead.WindowManagerHelper
import ni.devotion.floaty_chatheads.generated.FloatyOverlayFlutterApi
import ni.devotion.floaty_chatheads.generated.FloatyOverlayHostApi
import ni.devotion.floaty_chatheads.utils.Constants
import ni.devotion.floaty_chatheads.utils.NotificationVisibility
import ni.devotion.floaty_chatheads.utils.ContentSizeResolver
import ni.devotion.floaty_chatheads.utils.OverlayConfig
import java.nio.ByteBuffer

class FloatyContentJobService : Service(), FloatyOverlayHostApi {

    companion object {
        var instance: FloatyContentJobService? = null
        private const val DEBUG_LOG_MAX_SIZE = 50

        /** How long the overlay gets to handle onChatHeadClosed before its engine is destroyed. */
        private const val CLOSE_ACK_TIMEOUT_MS = 500L
    }

    var windowManager: WindowManager? = null
    var chatHeads: ChatHeads? = null
    private var overlayFlutterApi: FloatyOverlayFlutterApi? = null

    private lateinit var configPersistence: ConfigPersistence
    private lateinit var engineManager: OverlayEngineManager

    /** True once [closeWindow] stopped this service, so a second close is a no-op. */
    private var stopped = false

    /** The overlay-side messenger owned by the service (delegated). */
    val overlayMessenger: BasicMessageChannel<Any?>?
        get() = engineManager.overlayMessenger

    /** Whether the main app plugin is currently attached (delegated). */
    val mainAppConnected: Boolean
        get() = engineManager.mainAppConnected

    private val debugMessageLog = ArrayDeque<Map<String, Any?>>(DEBUG_LOG_MAX_SIZE)

    private fun logPigeonCall(method: String, args: Map<String, Any?> = emptyMap()) {
        if (!OverlayConfig.debugMode) return
        val entry = mapOf(
            "timestamp" to System.currentTimeMillis(),
            "method" to method,
            "args" to args,
        )
        synchronized(debugMessageLog) {
            if (debugMessageLog.size >= DEBUG_LOG_MAX_SIZE) {
                debugMessageLog.removeFirst()
            }
            debugMessageLog.addLast(entry)
        }
    }

    fun ensureOverlayEngine(entryPoint: String) {
        engineManager.ensureEngine(entryPoint)
    }

    fun destroyOverlayEngine() {
        engineManager.destroyEngine()
    }

    /**
     * Forwards a raw main app message to the overlay; [reply] is answered
     * exactly once, with null when there is no overlay engine.
     */
    fun forwardToOverlay(message: ByteBuffer?, reply: (ByteBuffer?) -> Unit) {
        engineManager.forwardToOverlay(message, reply)
    }

    fun persistConfig(entryPoint: String) {
        configPersistence.persist(entryPoint)
    }

    fun clearPersistedConfig() {
        configPersistence.clear()
    }

    fun onMainAppConnected() {
        engineManager.onMainAppConnected()
    }

    /**
     * Sets up the relay so main to overlay messages work, but does NOT
     * send the `connected:true` signal to the overlay.  Used during
     * `onAttachedToEngine` reconnection to avoid triggering the overlay's
     * queue flush before the main Dart side has registered its handlers.
     */
    fun onMainAppRelay() {
        engineManager.onMainAppRelay()
    }

    fun onMainAppDisconnected() {
        engineManager.onMainAppDisconnected()
        if (!OverlayConfig.persistOnAppClose) {
            closeWindow(true)
            FloatyChatheadsPlugin.isServiceRunning = false
        }
    }

    /**
     * Discriminated decision for how to initialize the overlay engine
     * during [onCreate]. Replaces a 3-level nested if/else where the
     * intent was buried behind state checks.
     */
    private sealed interface OverlayStartMode {
        /** A cached engine exists (started by show, prewarm or kept warm
         *  after a close); rewire Pigeon and the relay to it. */
        data class ReuseExistingEngine(
            val engine: io.flutter.embedding.engine.FlutterEngine,
        ) : OverlayStartMode

        /** Plugin is alive and populated [OverlayConfig]. Spin up a new
         *  engine and signal the overlay that main is connected. */
        data class StartForActivePlugin(val entryPoint: String) : OverlayStartMode

        /** No engine, no live plugin, but [OverlayConfig] is already
         *  populated (e.g. async start race). Use the entry point but do
         *  NOT call [ConfigPersistence.restore], which would overwrite live
         *  values with stale prefs. */
        data class StartFromExistingConfig(val entryPoint: String) : OverlayStartMode

        /** Cold restart after app death. Restore the full config from
         *  prefs (side effect inside [ConfigPersistence.restore]) and
         *  start the engine. */
        data class RestoreAfterDeath(val entryPoint: String) : OverlayStartMode

        /** Nothing to restore; log and exit early. */
        object NoSavedConfig : OverlayStartMode
    }

    private fun decideStartMode(): OverlayStartMode {
        val cached = FlutterEngineCache.getInstance()
            .get(Constants.OVERLAY_ENGINE_CACHE_TAG)
        if (cached != null) return OverlayStartMode.ReuseExistingEngine(cached)

        val pluginActive = FloatyChatheadsPlugin.activeInstance != null
        val savedEntryPoint = configPersistence.readEntryPoint()

        if (pluginActive) {
            return savedEntryPoint?.let { OverlayStartMode.StartForActivePlugin(it) }
                ?: OverlayStartMode.NoSavedConfig
        }

        val configAlreadyPopulated =
            OverlayConfig.contentWidth != null || OverlayConfig.contentHeight != null
        return if (configAlreadyPopulated) {
            savedEntryPoint?.let { OverlayStartMode.StartFromExistingConfig(it) }
                ?: OverlayStartMode.NoSavedConfig
        } else {
            configPersistence.restore()
                ?.let { OverlayStartMode.RestoreAfterDeath(it) }
                ?: OverlayStartMode.NoSavedConfig
        }
    }

    private fun attachPigeonTo(engine: io.flutter.embedding.engine.FlutterEngine) {
        FloatyOverlayHostApi.setUp(engine.dartExecutor, this)
        overlayFlutterApi = FloatyOverlayFlutterApi(engine.dartExecutor)
    }

    override fun onCreate() {
        OverlayConfig.logD { "onCreate() called. instance=$instance" }
        instance = this
        configPersistence = ConfigPersistence(this)
        engineManager = OverlayEngineManager(this)
        createNotificationChannel()
        showNotification()

        when (val mode = decideStartMode()) {
            is OverlayStartMode.ReuseExistingEngine -> {
                OverlayConfig.logD { "onCreate() reusing cached engine" }
                attachPigeonTo(mode.engine)
                engineManager.adoptEngine(mode.engine)
                connectReusedEngine()
            }
            is OverlayStartMode.StartForActivePlugin -> {
                OverlayConfig.logD {
                    "onCreate() plugin active, creating engine for '${mode.entryPoint}'"
                }
                engineManager.ensureEngine(mode.entryPoint)
                engineManager.cachedEngine()?.let(::attachPigeonTo)
                engineManager.onMainAppConnected()
            }
            is OverlayStartMode.StartFromExistingConfig -> {
                OverlayConfig.logD {
                    "onCreate() OverlayConfig already set " +
                        "(w=${OverlayConfig.contentWidth}, h=${OverlayConfig.contentHeight})" +
                        ", skipping restore() for '${mode.entryPoint}'"
                }
                engineManager.ensureEngine(mode.entryPoint)
                engineManager.cachedEngine()?.let(::attachPigeonTo)
            }
            is OverlayStartMode.RestoreAfterDeath -> {
                OverlayConfig.logD {
                    "onCreate() restoring engine for '${mode.entryPoint}'"
                }
                engineManager.ensureEngine(mode.entryPoint)
                engineManager.cachedEngine()?.let(::attachPigeonTo)
            }
            is OverlayStartMode.NoSavedConfig ->
                OverlayConfig.logW {
                    "onCreate() no saved config, cannot restore overlay"
                }
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        OverlayConfig.logD {
            "onStartCommand() called. chatHeads=$chatHeads, instance=$instance, " +
                "pluginSetupInProgress=${FloatyChatheadsPlugin.activeInstance?.pluginSetupInProgress}"
        }
        showNotification()

        if (!Settings.canDrawOverlays(this)) {
            OverlayConfig.logW { "onStartCommand() overlay permission missing, stopping" }
            stopSelf()
            return START_NOT_STICKY
        }

        val pluginBusy =
            FloatyChatheadsPlugin.activeInstance?.pluginSetupInProgress == true
        if (chatHeads != null || pluginBusy) {
            OverlayConfig.logD {
                "onStartCommand() skipping createWindow(). " +
                    "chatHeads=${chatHeads != null}, pluginBusy=$pluginBusy"
            }
            return stickyMode()
        }

        if (engineManager.cachedEngine() == null) startEngineFromIntent(intent)
        if (engineManager.cachedEngine() == null) {
            OverlayConfig.logW { "onStartCommand() no saved config or entry point, stopping" }
            stopSelf()
            return START_NOT_STICKY
        }

        try {
            createWindow()
        } catch (e: Exception) {
            OverlayConfig.logE { "onStartCommand() createWindow failed: $e" }
            stopSelf()
            return START_NOT_STICKY
        }
        return stickyMode()
    }

    /**
     * Connects the main app to a reused engine. While the plugin is still
     * setting up the show it sends `connected:true` itself, so only the
     * relay is marked connected here; otherwise the signal is sent now.
     */
    private fun connectReusedEngine() {
        val plugin = FloatyChatheadsPlugin.activeInstance ?: return
        if (plugin.pluginSetupInProgress) {
            engineManager.onMainAppRelay()
            return
        }
        engineManager.onMainAppConnected()
    }

    private fun stickyMode(): Int =
        if (OverlayConfig.persistOnAppClose) START_STICKY else START_NOT_STICKY

    /**
     * Starts the overlay engine from the entry point the plugin put in the
     * service [intent], for starts where no config was saved.
     */
    private fun startEngineFromIntent(intent: Intent?) {
        if (intent == null) return
        val entryPoint = intent.getStringExtra(Constants.EXTRA_ENTRY_POINT) ?: return
        if (intent.hasExtra(Constants.EXTRA_ENTRY_POINT_LIBRARY)) {
            OverlayConfig.entryPointLibrary =
                intent.getStringExtra(Constants.EXTRA_ENTRY_POINT_LIBRARY)
        }
        try {
            engineManager.ensureEngine(entryPoint)
        } catch (e: Exception) {
            OverlayConfig.logE { "startEngineFromIntent() failed: $e" }
            return
        }
        engineManager.cachedEngine()?.let(::attachPigeonTo)
        configPersistence.persist(entryPoint)
        if (FloatyChatheadsPlugin.activeInstance != null) engineManager.onMainAppConnected()
    }

    fun createWindow() {
        OverlayConfig.logD {
            "createWindow() called. instance=$instance, chatHeads=$chatHeads"
        }
        instance = this
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        chatHeads = ChatHeads(this)
        chatHeads?.add(id = "default")

        val engine = FlutterEngineCache.getInstance()
            .get(Constants.OVERLAY_ENGINE_CACHE_TAG)
        OverlayConfig.logD {
            "createWindow() engine=$engine, " +
                "contentW=${OverlayConfig.contentWidth}, " +
                "contentH=${OverlayConfig.contentHeight}, " +
                "entranceAnim=${OverlayConfig.entranceAnimation}"
        }
        if (engine != null) {
            FloatyOverlayHostApi.setUp(engine.dartExecutor, this)
            overlayFlutterApi = FloatyOverlayFlutterApi(engine.dartExecutor)

            chatHeads?.content?.attachEngine(engine)
        } else {
            OverlayConfig.logE {
                "createWindow() ENGINE IS NULL, overlay will not render!"
            }
        }

        val cw = OverlayConfig.contentWidth
        val ch = OverlayConfig.contentHeight
        if (cw != null || ch != null) {
            applyContentSize(cw, ch)
        }
        OverlayConfig.logD {
            "createWindow() done. " +
                "content.lp.w=${chatHeads?.content?.layoutParams?.width}, " +
                "content.lp.h=${chatHeads?.content?.layoutParams?.height}"
        }
    }

    fun addChatHead(id: String, icon: android.graphics.Bitmap?) {
        chatHeads?.add(id = id, icon = icon)
    }

    fun removeChatHead(id: String) {
        chatHeads?.remove(id)
    }

    /**
     * Removes the overlay window. When [stopService] is true the main app
     * is notified that the chathead was dismissed, the overlay gets
     * onChatHeadClosed, the foreground service is stopped and the overlay
     * engine is destroyed once the overlay answered, or paused and kept
     * for [OverlayConfig.keepEngineWarmMs] while the main app is attached.
     * The saved config is
     * cleared unless [keepConfig] is true. When [stopService] is false
     * only the Pigeon bindings are released so the caller can recreate
     * the window, and no closed event is sent. Safe to call repeatedly.
     */
    fun closeWindow(stopService: Boolean, keepConfig: Boolean = false) {
        OverlayConfig.logD {
            "closeWindow(stopService=$stopService) called. chatHeads=$chatHeads"
        }
        val closedId = removeWindows()

        if (!stopService) {
            engineManager.cachedEngine()?.let {
                FloatyOverlayHostApi.setUp(it.dartExecutor, IdleOverlayHostApi)
            }
            return
        }
        if (stopped) return

        try {
            FloatyChatheadsPlugin.activeInstance?.mainMessenger?.send(
                mapOf(
                    Constants.SYSTEM_ENVELOPE to Constants.CLOSED_PREFIX,
                    Constants.CLOSED_PREFIX to mapOf("id" to closedId),
                ),
            )
        } catch (_: Exception) { }

        val keepWarmMs = if (FloatyChatheadsPlugin.activeInstance != null) {
            OverlayConfig.keepEngineWarmMs
        } else {
            0L
        }
        stopAndRelease(closedId, keepConfig, keepWarmMs)
    }

    /**
     * Stops the service after a failed show without telling the main app
     * that the chathead was closed.
     */
    fun abortShow() {
        val closedId = removeWindows()
        if (stopped) return
        stopAndRelease(closedId, keepConfig = false, keepWarmMs = 0L)
    }

    /** Removes the overlay windows, if any, and returns the id of the top bubble. */
    private fun removeWindows(): String {
        val closedId = chatHeads?.topChatHead?.id ?: "default"
        chatHeads?.content?.detachEngine()
        chatHeads?.let { ch ->
            ch.cleanup()
            windowManager?.let {
                ch.removeAllViews()
                try {
                    it.removeView(ch)
                } catch (_: Exception) { }
            }
        }
        chatHeads = null
        windowManager = null
        return closedId
    }

    private fun stopAndRelease(closedId: String, keepConfig: Boolean, keepWarmMs: Long) {
        stopped = true
        if (!keepConfig) configPersistence.clear()

        @Suppress("DEPRECATION")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            stopForeground(true)
        }
        val notificationManager =
            getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.cancel(Constants.NOTIFICATION_ID)
        stopSelf()
        if (instance === this) instance = null

        releaseEngineAfterClose(closedId, keepWarmMs)
    }

    /**
     * Sends onChatHeadClosed to the overlay and releases its engine when
     * the overlay answers or after [CLOSE_ACK_TIMEOUT_MS], whichever comes
     * first, so the overlay's cleanup code gets a chance to run. With a
     * positive [keepWarmMs] the engine is paused and kept for that long
     * instead of destroyed.
     */
    private fun releaseEngineAfterClose(closedId: String, keepWarmMs: Long) {
        val api = overlayFlutterApi
        overlayFlutterApi = null
        val release = engineManager.detachEngine(keepWarmMs)
        val handler = Handler(Looper.getMainLooper())
        val finish = Runnable {
            handler.removeCallbacksAndMessages(null)
            try {
                release()
            } catch (_: Exception) { }
        }
        if (api == null) {
            finish.run()
            return
        }
        handler.postDelayed(finish, CLOSE_ACK_TIMEOUT_MS)
        try {
            api.onChatHeadClosed(closedId) { handler.post(finish) }
        } catch (_: Exception) {
            finish.run()
        }
    }

    private inline fun notifyOverlay(
        method: String,
        args: Map<String, Any?> = emptyMap(),
        call: FloatyOverlayFlutterApi.() -> Unit,
    ) {
        logPigeonCall(method, args)
        try {
            overlayFlutterApi?.call()
        } catch (_: Exception) { }
    }

    fun notifyChatHeadTapped(id: String) =
        notifyOverlay("onChatHeadTapped", mapOf("id" to id)) {
            onChatHeadTapped(id) { }
        }

    fun notifyChatHeadExpanded(id: String) =
        notifyOverlay("onChatHeadExpanded", mapOf("id" to id)) {
            onChatHeadExpanded(id) { }
        }

    fun notifyChatHeadCollapsed(id: String) =
        notifyOverlay("onChatHeadCollapsed", mapOf("id" to id)) {
            onChatHeadCollapsed(id) { }
        }

    fun notifyChatHeadDragStart(id: String, x: Double, y: Double) =
        notifyOverlay("onChatHeadDragStart", mapOf("id" to id, "x" to x, "y" to y)) {
            onChatHeadDragStart(id, x, y) { }
        }

    fun notifyChatHeadDragEnd(id: String, x: Double, y: Double) =
        notifyOverlay("onChatHeadDragEnd", mapOf("id" to id, "x" to x, "y" to y)) {
            onChatHeadDragEnd(id, x, y) { }
        }

    override fun resizeContent(width: Long, height: Long) {
        OverlayConfig.contentWidth = width.toInt()
        OverlayConfig.contentHeight = height.toInt()
        applyContentSize(width.toInt(), height.toInt())
    }

    /**
     * Sizes the content panel from Dart content sizes, see
     * [ContentSizeResolver]; half-screen values follow the current screen.
     */
    private fun applyContentSize(width: Int?, height: Int?) {
        val screen = WindowManagerHelper.getScreenSize()
        val dp = { value: Int -> WindowManagerHelper.dpToPx(value.toFloat()) }
        chatHeads?.content?.setContentSize(
            ContentSizeResolver.resolve(width, screen.widthPixels, dp),
            ContentSizeResolver.resolve(height, screen.heightPixels, dp),
        )
    }

    /** Re-applies half-screen sizes and re-places the bubbles after a rotation or resize. */
    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        val heads = chatHeads ?: return
        val cw = OverlayConfig.contentWidth
        val ch = OverlayConfig.contentHeight
        if (cw == ContentSizeResolver.HALF_SCREEN || ch == ContentSizeResolver.HALF_SCREEN) {
            applyContentSize(cw, ch)
        }
        heads.onScreenChanged()
    }

    /** Accepts overlay window flag updates; currently a no-op. */
    override fun updateFlag(flagIndex: Long) {
    }

    override fun closeOverlay() {
        closeWindow(true)
        FloatyChatheadsPlugin.isServiceRunning = false
    }

    override fun getOverlayPosition(): Map<String?, Any?> {
        val topChatHead = chatHeads?.topChatHead
        return mapOf(
            "x" to (topChatHead?.springX?.currentValue ?: 0.0),
            "y" to (topChatHead?.springY?.currentValue ?: 0.0),
        )
    }

    override fun updateBadgeFromOverlay(count: Long) {
        chatHeads?.updateBadge(count.toInt())
    }

    override fun getDebugInfo(): Map<String?, Any?> {
        val top = chatHeads?.topChatHead
        val info = mutableMapOf<String?, Any?>(
            "debugMode" to OverlayConfig.debugMode,
            "toggled" to (chatHeads?.toggled ?: false),
            "captured" to (chatHeads?.captured ?: false),
            "chatHeadCount" to (chatHeads?.chatHeads?.size ?: 0),
            "mainAppConnected" to mainAppConnected,
        )
        if (top != null) {
            info["topSpringXVelocity"] = top.springX.velocity
            info["topSpringYVelocity"] = top.springY.velocity
            info["topSpringXEnd"] = top.springX.endValue
            info["topSpringYEnd"] = top.springY.endValue
            info["topX"] = top.springX.currentValue
            info["topY"] = top.springY.currentValue
        }
        info["contentVisibility"] = when (chatHeads?.content?.visibility) {
            android.view.View.VISIBLE -> "VISIBLE"
            android.view.View.GONE -> "GONE"
            android.view.View.INVISIBLE -> "INVISIBLE"
            else -> "UNKNOWN"
        }
        synchronized(debugMessageLog) {
            info["messageLog"] = debugMessageLog.toList()
        }
        return info
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                Constants.NOTIFICATION_CHANNEL_ID,
                getString(R.string.floaty_notification_channel_name),
                NotificationManager.IMPORTANCE_LOW,
            )
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    private fun showNotification() {
        val pendingIntentFlags = if (
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
        ) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }

        val notificationIntent = packageManager
            .getLaunchIntentForPackage(packageName)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, notificationIntent, pendingIntentFlags,
        )

        val builder = NotificationCompat.Builder(
            this, Constants.NOTIFICATION_CHANNEL_ID,
        )
            .setContentTitle(
                if (OverlayConfig.notificationDescription != null)
                    OverlayConfig.notificationTitle
                else
                    getString(R.string.floaty_notification_running, OverlayConfig.notificationTitle)
            )
            .apply {
                OverlayConfig.notificationDescription?.let { setContentText(it) }
            }
            .setContentIntent(pendingIntent)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setVisibility(
                when (OverlayConfig.notificationVisibility) {
                    NotificationVisibility.PUBLIC -> NotificationCompat.VISIBILITY_PUBLIC
                    NotificationVisibility.SECRET -> NotificationCompat.VISIBILITY_SECRET
                    NotificationVisibility.PRIVATE -> NotificationCompat.VISIBILITY_PRIVATE
                },
            )

        if (OverlayConfig.notificationIcon != null) {
            builder.setLargeIcon(OverlayConfig.notificationIcon)
        }

        builder.setSmallIcon(R.drawable.ic_chathead)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                Constants.NOTIFICATION_ID,
                builder.build(),
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(Constants.NOTIFICATION_ID, builder.build())
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    /**
     * Runs the same teardown as [closeWindow] when the service is destroyed
     * without being closed first. Idempotent: windows already removed and
     * an engine already released are skipped, and the shared engine is
     * left alone when another service instance owns it.
     */
    override fun onDestroy() {
        OverlayConfig.logD { "onDestroy() called. instance=$instance" }
        removeWindows()
        if (instance === this) {
            instance = null
            FloatyChatheadsPlugin.isServiceRunning = false
            if (!stopped) {
                stopped = true
                overlayFlutterApi = null
                try {
                    engineManager.destroyEngine()
                } catch (_: Exception) { }
            }
        }
        val notificationManager =
            getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.cancel(Constants.NOTIFICATION_ID)
        super.onDestroy()
    }
}
