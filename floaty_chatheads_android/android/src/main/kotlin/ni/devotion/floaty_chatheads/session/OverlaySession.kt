package ni.devotion.floaty_chatheads.session

import ni.devotion.floaty_chatheads.services.OverlayController

/**
 * Process-wide state of the overlay: its settings and icons, the
 * controller of the running overlay service, and the show flags the
 * plugin and the service share. Settings and icons are immutable values
 * replaced as a whole.
 */
internal object OverlaySession {
    @Volatile var settings: OverlaySettings = OverlaySettings()

    @Volatile var icons: OverlayIcons = OverlayIcons()

    /** Controller of the running overlay service, or null when none runs. */
    @Volatile var controller: OverlayController? = null

    /** True while the plugin considers the overlay shown. */
    @Volatile var serviceRunning: Boolean = false

    /** Drops the decoded icons so their memory can be reclaimed. */
    fun releaseIcons() {
        icons = OverlayIcons()
    }
}
