package ni.devotion.floaty_chatheads.plugin

import android.content.Context
import android.graphics.Bitmap
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics
import ni.devotion.floaty_chatheads.generated.ChatHeadConfig
import ni.devotion.floaty_chatheads.generated.IconSourceMessage
import ni.devotion.floaty_chatheads.generated.IconSourceTypeMessage
import ni.devotion.floaty_chatheads.services.OverlayIconLoader
import ni.devotion.floaty_chatheads.session.OverlayIcons
import ni.devotion.floaty_chatheads.session.OverlaySession

/** Loads the icons of a show and of added bubbles off the main thread. */
internal object IconLoadUseCase {
    /**
     * Loads the four overlay icons of [config] in parallel, each bounded
     * by [OverlayIconLoader.ICON_LOAD_TIMEOUT_MS]. An icon that fails
     * keeps the one currently in [OverlaySession.icons], so a bad icon
     * never fails the show.
     */
    suspend fun loadOverlayIcons(context: Context, config: ChatHeadConfig): OverlayIcons = coroutineScope {
        val closeBackgroundSize = ChatHeadMetrics.CLOSE_SIZE + ChatHeadMetrics.CLOSE_ADDITIONAL_SIZE
        val bubble = async(Dispatchers.IO) {
            bounded { OverlayIconLoader.loadFromSource(context, config.chatheadIconSource) }
        }
        val close = async(Dispatchers.IO) {
            bounded { OverlayIconLoader.loadFromSource(context, config.closeIconSource, ChatHeadMetrics.CLOSE_SIZE) }
        }
        val closeBackground = async(Dispatchers.IO) {
            bounded { OverlayIconLoader.loadFromSource(context, config.closeBackgroundSource, closeBackgroundSize) }
        }
        val notification = async(Dispatchers.IO) {
            bounded { config.notificationIconAsset?.let { OverlayIconLoader.loadAsset(context, it) } }
        }
        val loadedBubble = bubble.await()
        val loadedClose = close.await()
        val loadedCloseBackground = closeBackground.await()
        val loadedNotification = notification.await()
        val previous = OverlaySession.icons
        OverlayIcons(
            bubble = loadedBubble ?: previous.bubble,
            close = loadedClose ?: previous.close,
            closeBackground = loadedCloseBackground ?: previous.closeBackground,
            closeIsWidget = config.closeIconSource?.type == IconSourceTypeMessage.BYTES,
            notification = loadedNotification ?: previous.notification,
        )
    }

    /** Loads the icon of an added bubble, or null without one. */
    suspend fun loadBubbleIcon(context: Context, source: IconSourceMessage?): Bitmap? =
        withContext(Dispatchers.IO) { OverlayIconLoader.loadFromSource(context, source) }

    private suspend fun bounded(load: () -> Bitmap?): Bitmap? = try {
        withTimeoutOrNull(OverlayIconLoader.ICON_LOAD_TIMEOUT_MS) { load() }
    } catch (e: CancellationException) {
        throw e
    } catch (_: Exception) {
        null
    }
}
