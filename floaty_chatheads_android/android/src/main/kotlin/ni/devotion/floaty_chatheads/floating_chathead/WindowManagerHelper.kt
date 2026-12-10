package ni.devotion.floaty_chatheads.floating_chathead

import android.content.res.Resources
import android.os.Build
import android.view.WindowInsets
import android.view.WindowManager

internal object WindowManagerHelper {
    fun getLayoutFlag(): Int = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
    } else {
        @Suppress("DEPRECATION")
        WindowManager.LayoutParams.TYPE_PHONE
    }

    /**
     * The usable screen size: from the current window metrics of [wm] on
     * API 30 and later, so it follows rotation, foldables and
     * multi-window, and from the display metrics otherwise.
     */
    fun getScreenSize(wm: WindowManager?): ScreenSize {
        if (wm != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val metrics = wm.currentWindowMetrics
            val insets = metrics.windowInsets.getInsetsIgnoringVisibility(
                WindowInsets.Type.navigationBars() or WindowInsets.Type.displayCutout(),
            )
            return ScreenSize.usable(
                metrics.bounds.width(),
                metrics.bounds.height(),
                insets.left,
                insets.top,
                insets.right,
                insets.bottom,
            )
        }
        val display = Resources.getSystem().displayMetrics
        return ScreenSize(display.widthPixels, display.heightPixels)
    }

    fun dpToPx(dp: Float) = (dp * Resources.getSystem().displayMetrics.density).toInt()
}
