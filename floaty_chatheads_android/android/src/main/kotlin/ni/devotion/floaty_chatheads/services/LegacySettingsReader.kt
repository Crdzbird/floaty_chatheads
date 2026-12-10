package ni.devotion.floaty_chatheads.services

import ni.devotion.floaty_chatheads.services.SettingsCodec.enumOr
import ni.devotion.floaty_chatheads.services.SettingsCodec.float
import ni.devotion.floaty_chatheads.services.SettingsCodec.int
import ni.devotion.floaty_chatheads.session.OverlaySettings
import ni.devotion.floaty_chatheads.session.OverlayTheme
import ni.devotion.floaty_chatheads.utils.Constants

/**
 * Reads the overlay saved field by field by 3.2.0 and earlier from the
 * entries of its preferences file. [parsePalette] decodes the palette
 * JSON and returns null when it is invalid.
 */
internal object LegacySettingsReader {
    fun read(
        prefs: Map<String, *>,
        current: OverlaySettings,
        parsePalette: (String) -> Map<String, Int>?,
    ): SavedOverlay? {
        if (prefs[Constants.PREF_HAS_SAVED_CONFIG] != true) return null
        val entryPoint = prefs[Constants.PREF_ENTRY_POINT] as? String ?: return null
        val defaults = OverlaySettings()
        val paletteJson = prefs[Constants.PREF_OVERLAY_PALETTE] as? String
        val palette = if (paletteJson == null) current.theme.overlayPalette else parsePalette(paletteJson)
        val theme = OverlayTheme(
            badgeColor = int(prefs[Constants.PREF_BADGE_COLOR]) ?: defaults.theme.badgeColor,
            badgeTextColor = int(prefs[Constants.PREF_BADGE_TEXT_COLOR]) ?: defaults.theme.badgeTextColor,
            bubbleBorderColor = int(prefs[Constants.PREF_BUBBLE_BORDER_COLOR]),
            bubbleBorderWidth = float(prefs[Constants.PREF_BUBBLE_BORDER_WIDTH]) ?: 0f,
            bubbleShadowColor = int(prefs[Constants.PREF_BUBBLE_SHADOW_COLOR]) ?: defaults.theme.bubbleShadowColor,
            closeTintColor = int(prefs[Constants.PREF_CLOSE_TINT_COLOR]),
            overlayPalette = palette,
        )
        val settings = current.copy(
            entryPointLibrary = prefs[Constants.PREF_ENTRY_POINT_LIBRARY] as? String,
            notificationVisibility = enumOr(
                prefs[Constants.PREF_NOTIFICATION_VISIBILITY],
                defaults.notificationVisibility,
            ),
            contentWidth = int(prefs[Constants.PREF_CONTENT_WIDTH]),
            contentHeight = int(prefs[Constants.PREF_CONTENT_HEIGHT]),
            snapEdge = enumOr(prefs[Constants.PREF_SNAP_EDGE], defaults.snapEdge),
            snapMargin = float(prefs[Constants.PREF_SNAP_MARGIN]) ?: defaults.snapMargin,
            persistPosition = prefs[Constants.PREF_PERSIST_POSITION] == true,
            entranceAnimation = enumOr(prefs[Constants.PREF_ENTRANCE_ANIMATION], defaults.entranceAnimation),
            panelAnchor = enumOr(prefs[Constants.PREF_PANEL_ANCHOR], defaults.panelAnchor),
            debugMode = prefs[Constants.PREF_DEBUG_MODE] == true,
            autoLaunchOnBackground = prefs[Constants.PREF_AUTO_LAUNCH_ON_BACKGROUND] == true,
            persistOnAppClose = prefs[Constants.PREF_PERSIST_ON_APP_CLOSE] == true,
            notificationTitle = prefs[Constants.PREF_NOTIFICATION_TITLE] as? String
                ?: defaults.notificationTitle,
            notificationDescription = prefs[Constants.PREF_NOTIFICATION_DESCRIPTION] as? String,
            theme = theme,
        )
        return SavedOverlay(entryPoint, settings)
    }
}
