package ni.devotion.floaty_chatheads.services

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import io.flutter.FlutterInjector
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeads
import ni.devotion.floaty_chatheads.generated.IconSourceMessage
import ni.devotion.floaty_chatheads.generated.IconSourceTypeMessage
import ni.devotion.floaty_chatheads.utils.OverlayConfig
import java.io.IOException
import java.io.InputStream
import java.net.HttpURLConnection
import java.net.URL

/**
 * Loads bitmaps from the three supported icon sources used by the plugin:
 * Flutter asset paths, network URLs, and in-memory byte arrays. All
 * methods are blocking and must be called from a background dispatcher.
 *
 * Images are downsampled while decoding so neither side ends up far above
 * the requested target size. Network loads enforce a connect and read
 * timeout so the worst case stays near [ICON_LOAD_TIMEOUT_MS].
 */
internal object OverlayIconLoader {
    /** Timeout (ms) for each icon load (network connect + read + decode). */
    const val ICON_LOAD_TIMEOUT_MS = 4_000L
    private const val NETWORK_CONNECT_TIMEOUT_MS = 3_000
    private const val NETWORK_READ_TIMEOUT_MS = 3_000

    /** Default decode target: the size of a chathead bubble in px. */
    val BUBBLE_TARGET_PX: Int
        get() = ChatHeads.CHAT_HEAD_SIZE

    /**
     * Resolves an icon from the new [IconSourceMessage], falling back to
     * a legacy asset-path string when the new field is null. Decodes at
     * roughly [targetPx] per side.
     *
     * Returns null when both inputs are null or when decoding fails.
     */
    fun loadFromSource(
        context: Context,
        source: IconSourceMessage?,
        legacyAsset: String?,
        targetPx: Int = BUBBLE_TARGET_PX,
    ): Bitmap? {
        if (source != null) {
            val bitmap = when (source.type) {
                IconSourceTypeMessage.ASSET ->
                    source.path?.let { loadAsset(context, it, targetPx) }
                IconSourceTypeMessage.NETWORK ->
                    source.path?.let { loadNetwork(it, targetPx) }
                IconSourceTypeMessage.BYTES ->
                    source.bytes?.let { decodeBytes(it, targetPx) }
            }
            if (bitmap == null) {
                OverlayConfig.logW {
                    "Failed to load icon from ${source.type}: ${source.path ?: "bytes"}"
                }
            }
            return bitmap
        }
        val bitmap = legacyAsset?.let { loadAsset(context, it, targetPx) }
        if (legacyAsset != null && bitmap == null) {
            OverlayConfig.logW { "Failed to load asset icon: $legacyAsset" }
        }
        return bitmap
    }

    /** Loads a Flutter asset by lookup key, decoded at roughly [targetPx]. */
    fun loadAsset(
        context: Context,
        assetPath: String,
        targetPx: Int = BUBBLE_TARGET_PX,
    ): Bitmap? = try {
        val flutterLoader = FlutterInjector.instance().flutterLoader()
        val lookupKey = flutterLoader.getLookupKeyForAsset(assetPath)
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        context.assets.open(lookupKey).use { decodeStream(it, bounds) }
        val options = sampledOptions(bounds, targetPx)
        context.assets.open(lookupKey).use { decodeStream(it, options) }
    } catch (_: IOException) {
        null
    }

    private fun decodeStream(stream: InputStream, options: BitmapFactory.Options): Bitmap? =
        BitmapFactory.decodeStream(stream, null, options)

    private fun decodeBytes(bytes: ByteArray, targetPx: Int): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
        return BitmapFactory.decodeByteArray(bytes, 0, bytes.size, sampledOptions(bounds, targetPx))
    }

    private fun sampledOptions(bounds: BitmapFactory.Options, targetPx: Int) =
        BitmapFactory.Options().apply {
            inSampleSize = IconSampling.sampleSize(bounds.outWidth, bounds.outHeight, targetPx)
        }

    /**
     * Loads a bitmap from a network URL with connect and read timeouts.
     * Blocks on the calling thread; the caller is responsible for
     * dispatching this off the UI thread.
     */
    private fun loadNetwork(url: String, targetPx: Int): Bitmap? {
        var connection: HttpURLConnection? = null
        return try {
            connection = (URL(url).openConnection() as HttpURLConnection).apply {
                doInput = true
                connectTimeout = NETWORK_CONNECT_TIMEOUT_MS
                readTimeout = NETWORK_READ_TIMEOUT_MS
                connect()
            }
            val bytes = connection.inputStream.use { it.readBytes() }
            decodeBytes(bytes, targetPx)
        } catch (_: Exception) {
            null
        } finally {
            connection?.disconnect()
        }
    }
}
