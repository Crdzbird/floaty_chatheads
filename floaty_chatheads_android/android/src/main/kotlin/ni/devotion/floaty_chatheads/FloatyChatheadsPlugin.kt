package ni.devotion.floaty_chatheads

import android.app.Activity
import android.content.Context
import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.PluginRegistry
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import ni.devotion.floaty_chatheads.generated.AddChatHeadConfig
import ni.devotion.floaty_chatheads.generated.ChatHeadConfig
import ni.devotion.floaty_chatheads.generated.FloatyHostApi
import ni.devotion.floaty_chatheads.generated.FlutterError
import ni.devotion.floaty_chatheads.plugin.AutoLaunchController
import ni.devotion.floaty_chatheads.plugin.IconFramePipeline
import ni.devotion.floaty_chatheads.plugin.IconLoadUseCase
import ni.devotion.floaty_chatheads.plugin.MainAppRelay
import ni.devotion.floaty_chatheads.plugin.ShowChatHeadUseCase
import ni.devotion.floaty_chatheads.services.MainEngineElection
import ni.devotion.floaty_chatheads.services.OverlayEngineCache
import ni.devotion.floaty_chatheads.services.OverlayPermissionHandler
import ni.devotion.floaty_chatheads.session.OverlaySession
import ni.devotion.floaty_chatheads.utils.FloatyLog
import java.nio.ByteBuffer

class FloatyChatheadsPlugin :
    FlutterPlugin,
    ActivityAware,
    FloatyHostApi,
    PluginRegistry.ActivityResultListener {

    companion object {
        /** Chooses the plugin instance that serves the main app. */
        private val election = MainEngineElection<FloatyChatheadsPlugin>()

        /**
         * The plugin instance serving the main app. Used by the service
         * to forward overlay messages to the main Dart side.
         */
        internal val activeInstance: FloatyChatheadsPlugin?
            get() = election.active
    }

    private var activity: Activity? = null
    private var context: Context? = null
    private var flutterPluginBinding: FlutterPlugin.FlutterPluginBinding? = null

    private val permissions = OverlayPermissionHandler()
    private val relay = MainAppRelay()
    private val iconFrames = IconFramePipeline()
    private val autoLaunch = AutoLaunchController({ context }, permissions)
    private val showUseCase = ShowChatHeadUseCase(this, autoLaunch)

    /** Sends natively created messages to the main Dart side, see [MainAppRelay.mainMessenger]. */
    internal val mainMessenger: BasicMessageChannel<Any?>?
        get() = relay.mainMessenger

    /**
     * True while a show is setting up the overlay, between starting the
     * service and creating the window. The service must not create the
     * window itself meanwhile.
     */
    @Volatile internal var pluginSetupInProgress = false

    /** Coroutine scope of this instance's time serving the main app. */
    internal var scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        private set

    /**
     * True when serving began while an overlay was already running: the
     * relay is set up but `connected:true` waits for [isChatHeadActive].
     */
    internal var pendingConnectionSignal = false

    /**
     * Records the engine attachment. Attachments from the overlay engine
     * are ignored; the others take part in [MainEngineElection], and the
     * chosen instance sets up the host API and the main to overlay relay.
     */
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        if (OverlayEngineCache.creatingOverlayEngine) return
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

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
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
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        FloatyHostApi.setUp(binding.binaryMessenger, this)
        relay.install(binding.binaryMessenger)
        val controller = OverlaySession.controller ?: return
        OverlaySession.serviceRunning = true
        pendingConnectionSignal = true
        controller.onMainAppRelay()
    }

    /**
     * Removes this instance's host API and relay. With [notifyOverlay]
     * the overlay is told that the main app disconnected.
     */
    private fun stopServing(notifyOverlay: Boolean) {
        val binding = flutterPluginBinding ?: return
        FloatyHostApi.setUp(binding.binaryMessenger, null)
        relay.uninstall(binding.binaryMessenger)
        pendingConnectionSignal = false
        autoLaunch.remove()
        scope.cancel()
        if (notifyOverlay) OverlaySession.controller?.onMainAppDisconnected()
    }

    /** Forwards a raw overlay message to the main Dart side, see [MainAppRelay.forwardToMain]. */
    internal fun forwardToMain(message: ByteBuffer?, reply: (ByteBuffer?) -> Unit) =
        relay.forwardToMain(message, reply)

    override fun checkPermission(): Boolean = permissions.check(context)

    override fun requestPermission(callback: (Result<Boolean>) -> Unit) =
        permissions.request(activity, callback)

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean =
        permissions.handleActivityResult(requestCode, context)

    override fun showChatHead(config: ChatHeadConfig, callback: (Result<Unit>) -> Unit) {
        val appContext = context
        if (appContext == null) {
            val message = "floaty_chatheads is not attached to a Flutter engine."
            return callback(Result.failure(FlutterError("not_attached", message, null)))
        }
        if (!permissions.check(appContext)) {
            val message = "The overlay permission (SYSTEM_ALERT_WINDOW) is not granted."
            return callback(Result.failure(FlutterError("permission_denied", message, null)))
        }
        permissions.requestNotificationPermission(activity)
        showUseCase.show(appContext, config, callback)
    }

    override fun closeChatHead() {
        iconFrames.clear()
        autoLaunch.remove()
        OverlaySession.controller?.closeWindow(true)
        OverlaySession.serviceRunning = false
        OverlaySession.releaseIcons()
    }

    /**
     * Returns whether the overlay service is running. The first call after
     * a deferred reconnect also sends the pending `connected:true` signal,
     * since it confirms the main Dart side has registered its handlers.
     */
    override fun isChatHeadActive(): Boolean {
        val running = OverlaySession.serviceRunning
        if (running && pendingConnectionSignal) {
            pendingConnectionSignal = false
            OverlaySession.controller?.onMainAppConnected()
        }
        return running
    }

    override fun addChatHead(config: AddChatHeadConfig, callback: (Result<Unit>) -> Unit) {
        val appContext = context ?: return callback(Result.success(Unit))
        scope.launch {
            val icon = IconLoadUseCase.loadBubbleIcon(appContext, config.iconSource)
            OverlaySession.controller?.addChatHead(config.id, icon, config.label)
            callback(Result.success(Unit))
        }
    }

    override fun removeChatHead(id: String) {
        iconFrames.remove(id)
        OverlaySession.controller?.removeChatHead(id)
    }

    override fun updateBadge(count: Long) {
        OverlaySession.controller?.chatHeads?.updateBadge(count.toInt())
    }

    override fun expandChatHead() {
        OverlaySession.controller?.chatHeads?.expand()
    }

    override fun collapseChatHead() {
        OverlaySession.controller?.chatHeads?.collapse()
    }

    /** Runs on the Pigeon background task queue; stops any icon loop of [id]. */
    override fun updateChatHeadIcon(id: String, rgbaBytes: ByteArray, width: Long, height: Long) =
        iconFrames.showFrame(id, rgbaBytes, width, height)

    /**
     * Runs on the Pigeon background task queue: renders [frames] once and
     * cycles them every [frameIntervalMs] until the icon of [id] changes,
     * [id] is removed or the chathead closes. Empty [frames] stop the loop.
     */
    override fun setChatHeadIconLoop(
        id: String,
        frames: List<ByteArray>,
        width: Long,
        height: Long,
        frameIntervalMs: Long,
    ) = iconFrames.startLoop(id, frames, width, height, frameIntervalMs)

    /**
     * Starts the overlay engine for [entryPoint] ahead of [showChatHead].
     * Does nothing when that engine already runs, or when an overlay is
     * on screen, since replacing its engine would tear it down.
     */
    override fun prewarmEngine(entryPoint: String, entryPointLibrary: String?) {
        val appContext = context ?: return
        if (OverlayEngineCache.isRunning(entryPoint, entryPointLibrary)) return
        if (OverlaySession.controller != null || pluginSetupInProgress) {
            FloatyLog.w { "prewarmEngine: an overlay is active, skipping" }
            return
        }
        try {
            OverlayEngineCache.startEngine(appContext, entryPoint, entryPointLibrary)
        } catch (e: Exception) {
            FloatyLog.e { "prewarmEngine failed: $e" }
        }
    }
}
