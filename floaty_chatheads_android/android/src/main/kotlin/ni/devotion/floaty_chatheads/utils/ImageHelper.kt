package ni.devotion.floaty_chatheads.utils

import android.graphics.Bitmap
import android.graphics.BlurMaskFilter
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.Rect
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics

/** Builds the circular, shadowed bubble bitmap from a source icon. */
internal object ImageHelper {
    fun getCircularBitmap(bitmap: Bitmap): Bitmap {
        val output = Bitmap.createBitmap(bitmap.width, bitmap.height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(output)
        val paint = Paint()
        val rect = Rect(0, 0, bitmap.width, bitmap.height)
        paint.isAntiAlias = true
        canvas.drawARGB(0, 0, 0, 0)
        paint.color = -0xbdbdbe
        canvas.drawCircle(output.width.toFloat() / 2, output.height.toFloat() / 2, output.width.toFloat() / 2, paint)
        paint.xfermode = PorterDuffXfermode(PorterDuff.Mode.SRC_IN)
        canvas.drawBitmap(bitmap, rect, rect, paint)
        val size = ChatHeadMetrics.CHAT_HEAD_SIZE
        return Bitmap.createScaledBitmap(output, size, size, true)
    }

    fun addShadow(src: Bitmap, shadowColor: Int): Bitmap {
        val bmOut = Bitmap.createBitmap(src.width + 10, src.height + 20, Bitmap.Config.ARGB_8888)
        val centerX = (bmOut.width / 2 - src.width / 2).toFloat()
        val centerY = (bmOut.height / 2 - src.height / 2).toFloat()
        val canvas = Canvas(bmOut)
        canvas.drawColor(0, PorterDuff.Mode.CLEAR)
        val ptBlur = Paint()
        ptBlur.maskFilter = BlurMaskFilter(6f, BlurMaskFilter.Blur.NORMAL)
        val offsetXY = IntArray(2)
        val bmAlpha = src.extractAlpha(ptBlur, offsetXY)
        val ptAlphaColor = Paint()
        ptAlphaColor.color = shadowColor
        canvas.drawBitmap(bmAlpha, centerX + offsetXY[0], centerY + offsetXY[1] + 4f, ptAlphaColor)
        bmAlpha.recycle()
        canvas.drawBitmap(src, centerX, centerY, null)
        return bmOut
    }
}
