package ni.devotion.floaty_chatheads.services

import ni.devotion.floaty_chatheads.session.OverlaySettings

/** What is saved to restore an overlay after app death. */
internal data class SavedOverlay(val entryPoint: String, val settings: OverlaySettings)
