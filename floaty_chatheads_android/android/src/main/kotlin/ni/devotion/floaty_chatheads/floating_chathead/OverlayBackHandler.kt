package ni.devotion.floaty_chatheads.floating_chathead

import android.os.Build
import android.view.KeyEvent
import android.view.View
import android.window.OnBackInvokedCallback
import android.window.OnBackInvokedDispatcher
import io.flutter.plugin.common.JSONMethodCodec
import io.flutter.plugin.common.MethodChannel
import ni.devotion.floaty_chatheads.services.OverlayEngineManager

/**
 * Handles Back while the panel is expanded: the overlay's navigator pops
 * its top route first, and only when there is nothing to pop does
 * [collapse] run. Uses [OnBackInvokedCallback] on API 33 and later, so it
 * keeps working with predictive back, and the Back key before that.
 */
internal class OverlayBackHandler(
    private val view: View,
    private val collapse: () -> Unit,
) {
    private var callback: Any? = null

    /** Starts handling Back; call when the panel expands. */
    fun register() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU || callback != null) return
        val dispatcher = view.findOnBackInvokedDispatcher() ?: return
        val onBack = OnBackInvokedCallback { onBack() }
        dispatcher.registerOnBackInvokedCallback(OnBackInvokedDispatcher.PRIORITY_DEFAULT, onBack)
        callback = onBack
    }

    /** Stops handling Back; call when the panel collapses or is removed. */
    fun unregister() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        val onBack = callback as? OnBackInvokedCallback ?: return
        view.findOnBackInvokedDispatcher()?.unregisterOnBackInvokedCallback(onBack)
        callback = null
    }

    /** Handles a Back key [event]; returns true when it was consumed. */
    fun onKey(event: KeyEvent): Boolean {
        if (event.keyCode != KeyEvent.KEYCODE_BACK) return false
        if (event.action == KeyEvent.ACTION_UP && !event.isCanceled) onBack()
        return true
    }

    /** Asks the overlay to pop a route and collapses when it did not. */
    fun onBack() {
        val engine = OverlayEngineManager.cachedEngine() ?: return collapse()
        val navigation = MethodChannel(
            engine.dartExecutor.binaryMessenger,
            NAVIGATION_CHANNEL,
            JSONMethodCodec.INSTANCE,
        )
        navigation.invokeMethod(POP_ROUTE, null, object : MethodChannel.Result {
            override fun success(result: Any?) {
                if (result != true) collapse()
            }

            override fun error(code: String, message: String?, details: Any?) = collapse()

            override fun notImplemented() = collapse()
        })
    }

    private companion object {
        const val NAVIGATION_CHANNEL = "flutter/navigation"
        const val POP_ROUTE = "popRoute"
    }
}
