package ni.devotion.floaty_chatheads.plugin

import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.StandardMessageCodec
import ni.devotion.floaty_chatheads.services.MessageBytes
import ni.devotion.floaty_chatheads.services.PendingReplies
import ni.devotion.floaty_chatheads.session.OverlaySession
import ni.devotion.floaty_chatheads.utils.Constants
import java.nio.ByteBuffer

/**
 * The main engine end of the messenger relay: forwards raw main app
 * messages to the running overlay and overlay messages to the main app.
 */
internal class MainAppRelay {
    /**
     * Sends natively created messages (for example the closed event) to
     * the main Dart side with [StandardMessageCodec]. Incoming messages
     * are handled by the raw relay.
     */
    var mainMessenger: BasicMessageChannel<Any?>? = null
        private set

    private var messenger: BinaryMessenger? = null

    /** Replies of overlay messages forwarded to the main engine. */
    private val replies = PendingReplies()

    fun install(binaryMessenger: BinaryMessenger) {
        messenger = binaryMessenger
        mainMessenger = BasicMessageChannel(binaryMessenger, Constants.MESSENGER_TAG, StandardMessageCodec.INSTANCE)
        binaryMessenger.setMessageHandler(Constants.MESSENGER_TAG) { message, reply ->
            val controller = OverlaySession.controller
            if (controller == null) {
                reply.reply(null)
                return@setMessageHandler
            }
            controller.forwardToOverlay(MessageBytes.copyForSend(message)) { reply.reply(it) }
        }
    }

    /** Removes the relay from [binaryMessenger] and answers waiting replies with null. */
    fun uninstall(binaryMessenger: BinaryMessenger) {
        binaryMessenger.setMessageHandler(Constants.MESSENGER_TAG, null)
        mainMessenger = null
        messenger = null
        replies.completeAll(null)
    }

    /**
     * Forwards the raw overlay [message] to the main Dart side and answers
     * [reply] exactly once: with the main side's reply, or with null when
     * the main engine is missing or detaches before it answers. [message]
     * must be a direct buffer ready to send; the reply is copied, since
     * its buffer is only valid during the callback.
     */
    fun forwardToMain(message: ByteBuffer?, reply: (ByteBuffer?) -> Unit) {
        val target = messenger
        if (target == null) {
            reply(null)
            return
        }
        val id = replies.add { reply(it as ByteBuffer?) }
        try {
            target.send(Constants.MESSENGER_TAG, message) { answer ->
                replies.complete(id, MessageBytes.copyForSend(answer))
            }
        } catch (_: Exception) {
            replies.complete(id, null)
        }
    }
}
