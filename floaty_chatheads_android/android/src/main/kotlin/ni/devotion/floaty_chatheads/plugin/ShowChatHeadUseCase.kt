package ni.devotion.floaty_chatheads.plugin

import android.content.Context
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.launch
import ni.devotion.floaty_chatheads.FloatyChatheadsPlugin
import ni.devotion.floaty_chatheads.generated.ChatHeadConfig
import ni.devotion.floaty_chatheads.generated.FlutterError
import ni.devotion.floaty_chatheads.services.ConfigPersistence
import ni.devotion.floaty_chatheads.services.OverlayEngineCache
import ni.devotion.floaty_chatheads.session.OverlaySession
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Shows the chathead: applies the settings, starts the engine and the
 * service at once, then loads the icons and creates the window. While it
 * runs [FloatyChatheadsPlugin.pluginSetupInProgress] is true, so the
 * service leaves the window to this flow.
 */
internal class ShowChatHeadUseCase(
    private val plugin: FloatyChatheadsPlugin,
    private val autoLaunch: AutoLaunchController,
) {
    /** Shows [config]; [callback] is answered exactly once. */
    fun show(appContext: Context, config: ChatHeadConfig, callback: (Result<Unit>) -> Unit) {
        val replied = AtomicBoolean(false)
        val reply: (Result<Unit>) -> Unit = { result ->
            if (replied.compareAndSet(false, true)) callback(result)
        }
        val fail: (String) -> Unit = { message ->
            reply(Result.failure(FlutterError("show_failed", message, null)))
        }
        if (!start(appContext, config, fail)) return
        val job = plugin.scope.launch { finish(appContext, config, reply, fail) }
        job.invokeOnCompletion { cause ->
            if (cause == null) return@invokeOnCompletion
            plugin.pluginSetupInProgress = false
            fail("Showing the chathead was cancelled.")
        }
    }

    /** Applies the settings and starts the engine and the service; false when that failed. */
    private fun start(appContext: Context, config: ChatHeadConfig, fail: (String) -> Unit): Boolean {
        try {
            if (OverlaySession.serviceRunning) OverlaySession.controller?.closeWindow(false)
            OverlaySession.serviceRunning = false
            OverlaySession.settings = ConfigMapper.toSettings(config, OverlaySession.settings)
            autoLaunch.lastEntryPoint = config.entryPoint
            OverlayLauncher.startEngine(appContext, config.entryPoint)
            plugin.pluginSetupInProgress = true
            if (OverlayLauncher.startService(appContext, config.entryPoint)) return true
            plugin.pluginSetupInProgress = false
            OverlayEngineCache.releaseIdleEngine(OverlaySession.settings.keepEngineWarmMs)
            fail("The overlay service could not be started.")
        } catch (e: Exception) {
            plugin.pluginSetupInProgress = false
            fail(e.message ?: e.toString())
        }
        return false
    }

    private suspend fun finish(
        appContext: Context,
        config: ChatHeadConfig,
        reply: (Result<Unit>) -> Unit,
        fail: (String) -> Unit,
    ) {
        try {
            OverlaySession.icons = IconLoadUseCase.loadOverlayIcons(appContext, config)
            val controller = OverlaySession.controller
            if (controller != null) {
                controller.closeWindow(false)
                controller.ensureOverlayEngine(config.entryPoint)
                controller.persistConfig(config.entryPoint)
                plugin.pendingConnectionSignal = false
                controller.onMainAppConnected()
                if (!StayReady.holdsNow(OverlaySession.settings)) controller.createWindow()
            } else {
                ConfigPersistence(appContext).persist(config.entryPoint, OverlaySession.settings)
            }
            OverlaySession.serviceRunning = true
            autoLaunch.update(appContext)
            reply(Result.success(Unit))
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            OverlaySession.serviceRunning = false
            abort()
            fail(e.message ?: e.toString())
        } finally {
            plugin.pluginSetupInProgress = false
        }
    }

    private fun abort() {
        try {
            val controller = OverlaySession.controller
            if (controller != null) return controller.abortShow()
            OverlayEngineCache.releaseIdleEngine(OverlaySession.settings.keepEngineWarmMs)
        } catch (_: Exception) { }
    }
}
