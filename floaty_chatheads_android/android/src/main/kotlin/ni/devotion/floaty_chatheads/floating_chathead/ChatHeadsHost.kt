package ni.devotion.floaty_chatheads.floating_chathead

import android.view.WindowManager
import ni.devotion.floaty_chatheads.session.OverlayIcons
import ni.devotion.floaty_chatheads.session.OverlaySettings

/** What the overlay views need from the code that shows them. */
internal interface ChatHeadsHost {
    /** Window manager of the overlay windows, or null once they are removed. */
    val windowManager: WindowManager?

    val settings: OverlaySettings

    val icons: OverlayIcons

    fun onChatHeadTapped(id: String)

    fun onChatHeadExpanded(id: String)

    fun onChatHeadCollapsed(id: String)

    fun onChatHeadDragStart(id: String, x: Double, y: Double)

    fun onChatHeadDragEnd(id: String, x: Double, y: Double)

    /** Called when the last bubble was removed or dropped on the close target. */
    fun onAllChatHeadsClosed()
}
