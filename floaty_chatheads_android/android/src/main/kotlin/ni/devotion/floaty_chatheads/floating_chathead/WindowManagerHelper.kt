package ni.devotion.floaty_chatheads.floating_chathead

import android.content.res.Resources
import android.os.Build
import android.util.TypedValue
import android.view.WindowInsets
import android.view.WindowManager
import ni.devotion.floaty_chatheads.services.FloatyContentJobService

class WindowManagerHelper {
    companion object {
        fun getLayoutFlag(): Int = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            WindowManager.LayoutParams.TYPE_PHONE
        }

        /**
         * The usable screen size: from the current window metrics on API
         * 30 and later, so it follows rotation, foldables and multi-window,
         * and from the display metrics before that.
         */
        fun getScreenSize(): ScreenSize {
            val wm = FloatyContentJobService.instance?.windowManager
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
        fun spToPx(sp: Float) = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, sp, Resources.getSystem().displayMetrics)
    }
}
