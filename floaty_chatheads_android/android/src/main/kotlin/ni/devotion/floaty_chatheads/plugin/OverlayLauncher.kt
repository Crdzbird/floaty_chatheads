package ni.devotion.floaty_chatheads.plugin

import android.app.ForegroundServiceStartNotAllowedException
import android.content.Context
import android.content.Intent
import android.os.Build
import ni.devotion.floaty_chatheads.services.FloatyOverlayService
import ni.devotion.floaty_chatheads.services.OverlayEngineCache
import ni.devotion.floaty_chatheads.session.OverlaySession
import ni.devotion.floaty_chatheads.utils.Constants
import ni.devotion.floaty_chatheads.utils.FloatyLog

/** Starts the overlay engine and the overlay service for a show. */
internal object OverlayLauncher {
    /**
     * Starts or reuses the overlay engine for [entryPoint] right away, so
     * the Dart isolate boots while the icons load. Goes through the
     * running overlay when there is one, so its pending replies are
     * answered if the engine is replaced.
     */
    fun startEngine(context: Context, entryPoint: String) {
        val controller = OverlaySession.controller
        if (controller != null) return controller.ensureOverlayEngine(entryPoint)
        OverlayEngineCache.startEngine(context, entryPoint, OverlaySession.settings.entryPointLibrary)
    }

    /**
     * Starts the overlay service with [entryPoint] and the current entry
     * point library as extras, so the service can start the engine itself.
     * Returns false instead of throwing when the system refuses the start,
     * for example a foreground service start from the background on
     * Android 12 and later.
     */
    fun startService(context: Context, entryPoint: String): Boolean {
        val intent = Intent(context, FloatyOverlayService::class.java)
            .putExtra(Constants.EXTRA_ENTRY_POINT, entryPoint)
            .putExtra(Constants.EXTRA_ENTRY_POINT_LIBRARY, OverlaySession.settings.entryPointLibrary)
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
            true
        } catch (e: IllegalStateException) {
            FloatyLog.w { "startOverlayService() refused: ${reason(e)}" }
            false
        } catch (e: SecurityException) {
            FloatyLog.w { "startOverlayService() refused: $e" }
            false
        }
    }

    private fun reason(e: IllegalStateException): String {
        val notAllowed = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            e is ForegroundServiceStartNotAllowedException
        if (notAllowed) return "foreground service start not allowed from the background"
        return e.toString()
    }
}
