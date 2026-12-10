package ni.devotion.floaty_chatheads

import android.app.Activity
import android.app.Application
import android.app.ForegroundServiceStartNotAllowedException
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.PluginRegistry
import io.flutter.plugin.common.StandardMessageCodec
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import ni.devotion.floaty_chatheads.generated.AddChatHeadConfig
import ni.devotion.floaty_chatheads.generated.ChatHeadConfig
import ni.devotion.floaty_chatheads.generated.FloatyHostApi
import ni.devotion.floaty_chatheads.generated.FlutterError
import ni.devotion.floaty_chatheads.generated.IconSourceMessage
import ni.devotion.floaty_chatheads.generated.NotificationVisibilityMessage
import ni.devotion.floaty_chatheads.generated.IconSourceTypeMessage
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeads
import ni.devotion.floaty_chatheads.services.AutoLaunchLifecycleCallbacks
import ni.devotion.floaty_chatheads.services.ChatHeadIcons
import ni.devotion.floaty_chatheads.services.ConfigPersistence
import ni.devotion.floaty_chatheads.services.FloatyContentJobService
import ni.devotion.floaty_chatheads.services.IconFrame
import ni.devotion.floaty_chatheads.services.IconFrameRenderer
import ni.devotion.floaty_chatheads.services.MainEngineElection
import ni.devotion.floaty_chatheads.services.MessageBytes
import ni.devotion.floaty_chatheads.services.OverlayEngineManager
import ni.devotion.floaty_chatheads.services.OverlayIconLoader
import ni.devotion.floaty_chatheads.services.OverlayPermissionHandler
import ni.devotion.floaty_chatheads.services.PendingReplies
import ni.devotion.floaty_chatheads.utils.Constants
import ni.devotion.floaty_chatheads.utils.EntranceAnimation
import ni.devotion.floaty_chatheads.utils.NotificationVisibility
import ni.devotion.floaty_chatheads.utils.OverlayConfig
import ni.devotion.floaty_chatheads.utils.PanelAnchor
import ni.devotion.floaty_chatheads.utils.SnapEdge
import java.nio.ByteBuffer
import java.util.concurrent.atomic.AtomicBoolean

class FloatyChatheadsPlugin :
    FlutterPlugin,
    ActivityAware,
    FloatyHostApi,
    PluginRegistry.ActivityResultListener {

    companion object {
        var isServiceRunning = false

        /** Chooses the plugin instance that serves the main app. */
        private val election = MainEngineElection<FloatyChatheadsPlugin>()

        /**
         * The plugin instance serving the main app. Used by the service
         * to forward overlay messages to the main Dart side.
         */
        val activeInstance: FloatyChatheadsPlugin?
            get() = election.active
    }

    private var activity: Activity? = null
    private var context: Context? = null

    /**
     * Sends natively created messages (for example the closed event) to
     * the main Dart side with [StandardMessageCodec]. Incoming messages
     * are handled by the raw relay on [mainBinaryMessenger].
     */
    var mainMessenger: BasicMessageChannel<Any?>? = null
        private set

    /** Main engine messenger the raw relay is installed on. */
    private var mainBinaryMessenger: BinaryMessenger? = null
    private var flutterPluginBinding: FlutterPlugin.FlutterPluginBinding? = null
    private var lifecycleCallbacks: AutoLaunchLifecycleCallbacks? = null

    private val permissions = OverlayPermissionHandler()

    /** Renders Dart icon frames off the main thread and shows them on it. */
    private val icons = ChatHeadIcons { id, bitmap ->
        FloatyContentJobService.instance?.chatHeads?.updateChatHeadIcon(id, bitmap)
    }

    /** Replies of overlay messages forwarded to the main engine. */
    private val mainReplies = PendingReplies()

    /** Entry point of the last shown overlay, reused by auto-launch. */
    private var lastEntryPoint: String? = null

    /**
     * True while [showChatHead] is setting up the overlay (between
     * `startForegroundService` and the coroutine completing).
     * When set, [FloatyContentJobService.onStartCommand] must NOT
     * call `createWindow()`; the coroutine will do it after icons
     * are loaded and OverlayConfig is fully populated.
     */
    internal var pluginSetupInProgress = false

    /**
     * Coroutine scope tied to the plugin's engine attachment lifecycle.
     * Cancelled in [onDetachedFromEngine] to prevent leaks.
     */
    private var pluginScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    /**
     * True when `onAttachedToEngine` detected an existing overlay and set
     * up the relay, but deferred the `connected:true` signal.  Cleared
     * when `isChatHeadActive()` triggers the actual signal.
     */
    private var pendingConnectionSignal = false

    /**
     * Records the engine attachment. Attachments from the overlay engine
     * are ignored; the others take part in [MainEngineElection], and the
     * chosen instance sets up the host API and the main to overlay relay.
     */
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        if (OverlayEngineManager.creatingOverlayEngine) return
        flutterPluginBinding = binding
        context = binding.applicationContext
        applyElection(election.engineAttached(this))
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applyElection(election.engineDetached(this))
        flutterPluginBinding = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addActivityResultListener(this)
        applyElection(election.activityAttached(this))
    }

    override fun onDetachedFromActivity() {
        activity = null
        election.activityDetached(this)
    }

    override fun onReattachedToActivityForConfigChanges(
        binding: ActivityPluginBinding,
    ) {
        activity = binding.activity
        binding.addActivityResultListener(this)
        applyElection(election.activityAttached(this))
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    private fun applyElection(change: MainEngineElection.Change<FloatyChatheadsPlugin>?) {
        if (change == null) return
        change.old?.stopServing(notifyOverlay = change.new == null)
        change.new?.startServing()
    }

    /**
     * Sets up the host API and the main to overlay relay on this
     * instance's engine. When the service is already running, the relay
     * is wired but the `connected:true` signal is deferred until
     * [isChatHeadActive].
     */
    private fun startServing() {
        val binding = flutterPluginBinding ?: return
        pluginScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        FloatyHostApi.setUp(binding.binaryMessenger, this)

        mainBinaryMessenger = binding.binaryMessenger
        mainMessenger = BasicMessageChannel(
            binding.binaryMessenger,
            Constants.MESSENGER_TAG,
            StandardMessageCodec.INSTANCE,
        )
        binding.binaryMessenger.setMessageHandler(Constants.MESSENGER_TAG) { message, reply ->
            val service = FloatyContentJobService.instance
            if (service == null) {
                reply.reply(null)
                return@setMessageHandler
            }
            service.forwardToOverlay(MessageBytes.copyForSend(message)) { reply.reply(it) }
        }

        val service = FloatyContentJobService.instance
        if (service != null) {
            isServiceRunning = true
            pendingConnectionSignal = true
            service.onMainAppRelay()
        }
    }

    /**
     * Removes this instance's host API and relay. With [notifyOverlay]
     * the overlay is told that the main app disconnected.
     */
    private fun stopServing(notifyOverlay: Boolean) {
        val binding = flutterPluginBinding ?: return
        FloatyHostApi.setUp(binding.binaryMessenger, null)
        binding.binaryMessenger.setMessageHandler(Constants.MESSENGER_TAG, null)
        mainMessenger = null
        mainBinaryMessenger = null
        mainReplies.completeAll(null)
        pendingConnectionSignal = false
        removeAutoLaunchCallbacks()
        pluginScope.cancel()

        if (notifyOverlay) FloatyContentJobService.instance?.onMainAppDisconnected()
    }

    /**
     * Forwards the raw overlay [message] to the main Dart side and answers
     * [reply] exactly once: with the main side's reply, or with null when
     * the main engine is missing or detaches before it answers. [message]
     * must be a direct buffer ready to send; the reply is copied, since
     * its buffer is only valid during the callback.
     */
    internal fun forwardToMain(message: ByteBuffer?, reply: (ByteBuffer?) -> Unit) {
        val messenger = mainBinaryMessenger
        if (messenger == null) {
            reply(null)
            return
        }
        val id = mainReplies.add { reply(it as ByteBuffer?) }
        try {
            messenger.send(Constants.MESSENGER_TAG, message) { answer ->
                mainReplies.complete(id, MessageBytes.copyForSend(answer))
            }
        } catch (_: Exception) {
            mainReplies.complete(id, null)
        }
    }

    override fun checkPermission(): Boolean = permissions.check(context)

    override fun requestPermission(callback: (Result<Boolean>) -> Unit) =
        permissions.request(activity, callback)

    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?,
    ): Boolean = permissions.handleActivityResult(requestCode, context)

    override fun showChatHead(
        config: ChatHeadConfig,
        callback: (Result<Unit>) -> Unit,
    ) {
        val appContext = context ?: run {
            callback(
                Result.failure(
                    FlutterError(
                        "not_attached",
                        "floaty_chatheads is not attached to a Flutter engine.",
                        null,
                    ),
                ),
            )
            return
        }
        if (!permissions.check(appContext)) {
            callback(
                Result.failure(
                    FlutterError(
                        "permission_denied",
                        "The overlay permission (SYSTEM_ALERT_WINDOW) is not granted.",
                        null,
                    ),
                ),
            )
            return
        }
        permissions.requestNotificationPermission(activity)

        val replied = AtomicBoolean(false)
        val reply: (Result<Unit>) -> Unit = { result ->
            if (replied.compareAndSet(false, true)) callback(result)
        }
        val fail: (String) -> Unit = { message ->
            reply(Result.failure(FlutterError("show_failed", message, null)))
        }

        try {
            if (isServiceRunning) {
                FloatyContentJobService.instance?.closeWindow(false)
            }
            isServiceRunning = false

            applyConfigToOverlayConfig(config)
            lastEntryPoint = config.entryPoint
            startOverlayEngine(appContext, config.entryPoint)

            pluginSetupInProgress = true
            if (!startOverlayService(appContext, config.entryPoint)) {
                pluginSetupInProgress = false
                OverlayEngineManager.releaseIdleEngine(OverlayConfig.keepEngineWarmMs)
                fail("The overlay service could not be started.")
                return
            }
        } catch (e: Exception) {
            pluginSetupInProgress = false
            fail(e.message ?: e.toString())
            return
        }

        val job = pluginScope.launch {
            try {
                val chatheadIcon = async(Dispatchers.IO) {
                    loadIconOrNull {
                        OverlayIconLoader.loadFromSource(
                            appContext, config.chatheadIconSource, config.chatheadIconAsset,
                        )
                    }
                }
                val closeIcon = async(Dispatchers.IO) {
                    loadIconOrNull {
                        OverlayIconLoader.loadFromSource(
                            appContext, config.closeIconSource, config.closeIconAsset,
                            ChatHeads.CLOSE_SIZE,
                        )
                    }
                }
                val closeBg = async(Dispatchers.IO) {
                    loadIconOrNull {
                        OverlayIconLoader.loadFromSource(
                            appContext, config.closeBackgroundSource, config.closeBackgroundAsset,
                            ChatHeads.CLOSE_SIZE + ChatHeads.CLOSE_ADDITIONAL_SIZE,
                        )
                    }
                }
                val notificationIcon = async(Dispatchers.IO) {
                    loadIconOrNull {
                        config.notificationIconAsset?.let {
                            OverlayIconLoader.loadAsset(appContext, it)
                        }
                    }
                }

                chatheadIcon.await()?.let { OverlayConfig.floatingIcon = it }
                closeIcon.await()?.let { OverlayConfig.closeIcon = it }
                closeBg.await()?.let { OverlayConfig.backgroundCloseIcon = it }
                notificationIcon.await()?.let { OverlayConfig.notificationIcon = it }

                OverlayConfig.closeIconIsWidget =
                    config.closeIconSource?.type == IconSourceTypeMessage.BYTES

                val service = FloatyContentJobService.instance
                if (service != null) {
                    service.closeWindow(false)
                    service.ensureOverlayEngine(config.entryPoint)
                    service.persistConfig(config.entryPoint)
                    pendingConnectionSignal = false
                    service.onMainAppConnected()
                    service.createWindow()
                } else {
                    ConfigPersistence(appContext).persist(config.entryPoint)
                }

                isServiceRunning = true
                updateAutoLaunchCallbacks(appContext)
                reply(Result.success(Unit))
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                isServiceRunning = false
                try {
                    val service = FloatyContentJobService.instance
                    if (service != null) {
                        service.abortShow()
                    } else {
                        OverlayEngineManager.releaseIdleEngine(OverlayConfig.keepEngineWarmMs)
                    }
                } catch (_: Exception) { }
                fail(e.message ?: e.toString())
            } finally {
                pluginSetupInProgress = false
            }
        }
        job.invokeOnCompletion { cause ->
            if (cause != null) {
                pluginSetupInProgress = false
                fail("Showing the chathead was cancelled.")
            }
        }
    }

    /**
     * Starts or reuses the overlay engine for [entryPoint] right away, so
     * the Dart isolate boots while the icons load. Goes through the
     * running service when there is one, so its pending replies are
     * answered if the engine is replaced.
     */
    private fun startOverlayEngine(appContext: Context, entryPoint: String) {
        val service = FloatyContentJobService.instance
        if (service != null) {
            service.ensureOverlayEngine(entryPoint)
            return
        }
        OverlayEngineManager.startEngine(appContext, entryPoint, OverlayConfig.entryPointLibrary)
    }

    /**
     * Runs the blocking icon [load] bounded by
     * [OverlayIconLoader.ICON_LOAD_TIMEOUT_MS]. Returns null on timeout or
     * failure so a bad icon never fails the whole show.
     */
    private suspend fun loadIconOrNull(load: () -> Bitmap?): Bitmap? = try {
        withTimeoutOrNull(OverlayIconLoader.ICON_LOAD_TIMEOUT_MS) { load() }
    } catch (e: CancellationException) {
        throw e
    } catch (_: Exception) {
        null
    }

    override fun closeChatHead() {
        icons.clear()
        removeAutoLaunchCallbacks()
        FloatyContentJobService.instance?.closeWindow(true)
        isServiceRunning = false
        OverlayConfig.releaseIcons()
    }

    /**
     * Returns whether the overlay service is running. The first call after
     * a deferred reconnect also sends the pending `connected:true` signal,
     * since it confirms the main Dart side has registered its handlers.
     */
    override fun isChatHeadActive(): Boolean {
        if (isServiceRunning && pendingConnectionSignal) {
            pendingConnectionSignal = false
            FloatyContentJobService.instance?.onMainAppConnected()
        }
        return isServiceRunning
    }

    override fun addChatHead(
        config: AddChatHeadConfig,
        callback: (Result<Unit>) -> Unit,
    ) {
        val ctx = context ?: run {
            callback(Result.success(Unit))
            return
        }
        pluginScope.launch {
            val icon = withContext(Dispatchers.IO) {
                OverlayIconLoader.loadFromSource(ctx, config.iconSource, config.iconAsset)
            }
            FloatyContentJobService.instance?.addChatHead(config.id, icon)
            callback(Result.success(Unit))
        }
    }

    override fun removeChatHead(id: String) {
        icons.remove(id)
        FloatyContentJobService.instance?.removeChatHead(id)
    }

    override fun updateBadge(count: Long) {
        FloatyContentJobService.instance?.chatHeads?.updateBadge(count.toInt())
    }

    override fun expandChatHead() {
        FloatyContentJobService.instance?.chatHeads?.expand()
    }

    override fun collapseChatHead() {
        FloatyContentJobService.instance?.chatHeads?.collapse()
    }

    /**
     * Runs on the Pigeon background task queue: the bitmap is rendered
     * here and only the view update is posted to the main thread. Stops
     * any icon loop of [id].
     */
    override fun updateChatHeadIcon(
        id: String,
        rgbaBytes: ByteArray,
        width: Long,
        height: Long,
    ) {
        if (!IconFrameRenderer.isValidFrame(width, height, rgbaBytes.size)) {
            android.util.Log.w(
                OverlayConfig.TAG,
                "updateChatHeadIcon: invalid dimensions " +
                    "${width}x$height (size=${rgbaBytes.size})",
            )
            return
        }
        icons.showFrame(id, IconFrame(rgbaBytes, width.toInt(), height.toInt()))
    }

    /**
     * Runs on the Pigeon background task queue: renders [frames] once and
     * cycles them on the main thread every [frameIntervalMs] until the
     * icon of [id] changes, [id] is removed or the chathead closes. An
     * empty [frames] stops the current loop.
     */
    override fun setChatHeadIconLoop(
        id: String,
        frames: List<ByteArray>,
        width: Long,
        height: Long,
        frameIntervalMs: Long,
    ) {
        val invalid = frames.any { !IconFrameRenderer.isValidFrame(width, height, it.size) }
        if (invalid) {
            android.util.Log.w(
                OverlayConfig.TAG,
                "setChatHeadIconLoop: invalid frames for ${width}x$height",
            )
            return
        }
        val decoded = frames.map { IconFrame(it, width.toInt(), height.toInt()) }
        icons.startLoop(id, decoded, frameIntervalMs)
    }

    /**
     * Starts the overlay engine for [entryPoint] ahead of [showChatHead].
     * Does nothing when that engine already runs, or when an overlay is
     * on screen, since replacing its engine would tear it down.
     */
    override fun prewarmEngine(entryPoint: String, entryPointLibrary: String?) {
        val appContext = context ?: return
        if (OverlayEngineManager.isRunning(entryPoint, entryPointLibrary)) return
        if (FloatyContentJobService.instance != null || pluginSetupInProgress) {
            OverlayConfig.logW { "prewarmEngine: an overlay is active, skipping" }
            return
        }
        try {
            OverlayEngineManager.startEngine(appContext, entryPoint, entryPointLibrary)
        } catch (e: Exception) {
            OverlayConfig.logE { "prewarmEngine failed: $e" }
        }
    }

    /**
     * Starts the overlay service with [entryPoint] and the current entry
     * point library as extras, so the service can start the engine itself.
     * Returns false instead of throwing when the system refuses the start,
     * for example a foreground service start from the background on
     * Android 12 and later.
     */
    private fun startOverlayService(appContext: Context, entryPoint: String?): Boolean {
        val serviceIntent = Intent(appContext, FloatyContentJobService::class.java)
        if (entryPoint != null) {
            serviceIntent.putExtra(Constants.EXTRA_ENTRY_POINT, entryPoint)
            serviceIntent.putExtra(
                Constants.EXTRA_ENTRY_POINT_LIBRARY,
                OverlayConfig.entryPointLibrary,
            )
        }
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                appContext.startForegroundService(serviceIntent)
            } else {
                appContext.startService(serviceIntent)
            }
            true
        } catch (e: IllegalStateException) {
            val reason = if (
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                e is ForegroundServiceStartNotAllowedException
            ) {
                "foreground service start not allowed from the background"
            } else {
                e.toString()
            }
            OverlayConfig.logW { "startOverlayService() refused: $reason" }
            false
        } catch (e: SecurityException) {
            OverlayConfig.logW { "startOverlayService() refused: $e" }
            false
        }
    }

    /**
     * Copies the Pigeon-side [config] into the shared [OverlayConfig]
     * singleton so it is observable from native views when the service
     * starts. Synchronous on purpose: the service reads these values
     * from `onCreate` and the chatHeads view from `onDraw`.
     */
    private fun applyConfigToOverlayConfig(config: ChatHeadConfig) {
        config.notificationTitle?.let { OverlayConfig.notificationTitle = it }
        OverlayConfig.notificationDescription = config.notificationDescription
        OverlayConfig.notificationVisibility = when (config.notificationVisibility) {
            NotificationVisibilityMessage.VISIBILITY_PUBLIC -> NotificationVisibility.PUBLIC
            NotificationVisibilityMessage.VISIBILITY_SECRET -> NotificationVisibility.SECRET
            NotificationVisibilityMessage.VISIBILITY_PRIVATE -> NotificationVisibility.PRIVATE
        }
        OverlayConfig.entryPointLibrary = config.entryPointLibrary
        OverlayConfig.contentWidth = config.contentWidth?.toInt()
        OverlayConfig.contentHeight = config.contentHeight?.toInt()

        OverlayConfig.snapEdge = when (config.snapEdge) {
            ni.devotion.floaty_chatheads.generated.SnapEdgeMessage.BOTH -> SnapEdge.BOTH
            ni.devotion.floaty_chatheads.generated.SnapEdgeMessage.LEFT -> SnapEdge.LEFT
            ni.devotion.floaty_chatheads.generated.SnapEdgeMessage.RIGHT -> SnapEdge.RIGHT
            ni.devotion.floaty_chatheads.generated.SnapEdgeMessage.NONE -> SnapEdge.NONE
        }
        OverlayConfig.snapMargin = config.snapMargin.toFloat()
        OverlayConfig.persistPosition = config.persistPosition
        OverlayConfig.entranceAnimation = when (config.entranceAnimation) {
            ni.devotion.floaty_chatheads.generated.EntranceAnimationMessage.NONE ->
                EntranceAnimation.NONE
            ni.devotion.floaty_chatheads.generated.EntranceAnimationMessage.POP ->
                EntranceAnimation.POP
            ni.devotion.floaty_chatheads.generated.EntranceAnimationMessage.SLIDE_FROM_EDGE ->
                EntranceAnimation.SLIDE_FROM_EDGE
            ni.devotion.floaty_chatheads.generated.EntranceAnimationMessage.FADE ->
                EntranceAnimation.FADE
        }
        OverlayConfig.panelAnchor = when (config.panelAnchor) {
            ni.devotion.floaty_chatheads.generated.PanelAnchorMessage.BELOW ->
                PanelAnchor.BELOW
            ni.devotion.floaty_chatheads.generated.PanelAnchorMessage.ABOVE ->
                PanelAnchor.ABOVE
            ni.devotion.floaty_chatheads.generated.PanelAnchorMessage.AUTO ->
                PanelAnchor.AUTO
        }
        OverlayConfig.debugMode = config.debugMode
        OverlayConfig.keepEngineWarmMs = config.keepEngineWarmMs ?: 0L
        OverlayConfig.autoLaunchOnBackground = config.autoLaunchOnBackground
        OverlayConfig.persistOnAppClose = config.persistOnAppClose
        config.theme?.let { theme ->
            theme.badgeColor?.let { OverlayConfig.badgeColor = it.toInt() }
            theme.badgeTextColor?.let { OverlayConfig.badgeTextColor = it.toInt() }
            theme.bubbleBorderColor?.let { OverlayConfig.bubbleBorderColor = it.toInt() }
            theme.bubbleBorderWidth?.let { OverlayConfig.bubbleBorderWidth = it.toFloat() }
            theme.bubbleShadowColor?.let { OverlayConfig.bubbleShadowColor = it.toInt() }
            theme.closeTintColor?.let { OverlayConfig.closeTintColor = it.toInt() }
            theme.overlayPalette?.let { palette ->
                OverlayConfig.overlayPalette = palette
                    .filterKeys { it != null }
                    .filterValues { it != null }
                    .map { (k, v) -> k!! to v!!.toInt() }
                    .toMap()
            }
        }
    }

    private fun updateAutoLaunchCallbacks(appContext: Context) {
        val app = appContext as? Application ?: return
        removeAutoLaunchCallbacks()
        if (OverlayConfig.autoLaunchOnBackground) {
            val callbacks = AutoLaunchLifecycleCallbacks(this)
            app.registerActivityLifecycleCallbacks(callbacks)
            lifecycleCallbacks = callbacks
        }
    }

    private fun removeAutoLaunchCallbacks() {
        lifecycleCallbacks?.let { cb ->
            (context as? Application)?.unregisterActivityLifecycleCallbacks(cb)
            lifecycleCallbacks = null
        }
    }

    /**
     * Called by [AutoLaunchLifecycleCallbacks] when all activities have moved
     * to the background. Shows the chathead if it is not already visible.
     */
    internal fun onAppBackgrounded() {
        if (!OverlayConfig.autoLaunchOnBackground) return
        if (isServiceRunning) return
        val appContext = context ?: return
        if (!permissions.check(appContext)) return
        val entryPoint = lastEntryPoint
            ?: ConfigPersistence(appContext).readEntryPoint()
            ?: return

        try {
            startOverlayEngine(appContext, entryPoint)
        } catch (e: Exception) {
            OverlayConfig.logE { "onAppBackgrounded() engine start failed: $e" }
            return
        }
        if (!startOverlayService(appContext, entryPoint)) {
            OverlayEngineManager.releaseIdleEngine(OverlayConfig.keepEngineWarmMs)
            return
        }

        val service = FloatyContentJobService.instance
        if (service != null) {
            try {
                service.ensureOverlayEngine(entryPoint)
                service.persistConfig(entryPoint)
                service.onMainAppConnected()
                if (service.chatHeads == null) service.createWindow()
            } catch (e: Exception) {
                OverlayConfig.logE { "onAppBackgrounded() failed: $e" }
                service.abortShow()
                return
            }
        }
        isServiceRunning = true
    }

    /**
     * Called by [AutoLaunchLifecycleCallbacks] when the app returns to the
     * foreground. Closes the auto-launched chathead.
     */
    internal fun onAppForegrounded() {
        if (!OverlayConfig.autoLaunchOnBackground) return
        if (!isServiceRunning) return
        FloatyContentJobService.instance?.closeWindow(true, keepConfig = true)
        isServiceRunning = false
    }
}
