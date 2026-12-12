package ni.devotion.floaty_chatheads.services

import ni.devotion.floaty_chatheads.session.OverlaySettings
import ni.devotion.floaty_chatheads.session.OverlayTheme

/**
 * Pure conversion of a [SavedOverlay] to and from a map of JSON values.
 * The keep-warm time is not saved, a missing palette keeps the current
 * one, like the 3.2.0 format, and missing semantics read as the built-in
 * text.
 */
internal object SettingsCodec {
    fun encode(saved: SavedOverlay): Map<String, Any?> {
        val settings = saved.settings
        val theme = settings.theme
        return mapOf(
            "entryPoint" to saved.entryPoint,
            "entryPointLibrary" to settings.entryPointLibrary,
            "notificationTitle" to settings.notificationTitle,
            "notificationDescription" to settings.notificationDescription,
            "notificationVisibility" to settings.notificationVisibility.name,
            "contentWidth" to settings.contentWidth,
            "contentHeight" to settings.contentHeight,
            "snapEdge" to settings.snapEdge.name,
            "snapMargin" to settings.snapMargin,
            "persistPosition" to settings.persistPosition,
            "entranceAnimation" to settings.entranceAnimation.name,
            "panelAnchor" to settings.panelAnchor.name,
            "debugMode" to settings.debugMode,
            "autoLaunchOnBackground" to settings.autoLaunchOnBackground,
            "persistOnAppClose" to settings.persistOnAppClose,
            "stayReadyInForeground" to settings.stayReadyInForeground,
            "badgeColor" to theme.badgeColor,
            "badgeTextColor" to theme.badgeTextColor,
            "bubbleBorderColor" to theme.bubbleBorderColor,
            "bubbleBorderWidth" to theme.bubbleBorderWidth,
            "bubbleShadowColor" to theme.bubbleShadowColor,
            "closeTintColor" to theme.closeTintColor,
            "overlayPalette" to theme.overlayPalette,
            "semantics" to SemanticsCodec.encode(settings.semantics),
        )
    }

    /** Reads [map]; null without an entry point. [current] supplies what is not saved. */
    fun decode(map: Map<String, Any?>, current: OverlaySettings): SavedOverlay? {
        val entryPoint = map["entryPoint"] as? String ?: return null
        val defaults = OverlaySettings()
        val theme = OverlayTheme(
            badgeColor = int(map["badgeColor"]) ?: defaults.theme.badgeColor,
            badgeTextColor = int(map["badgeTextColor"]) ?: defaults.theme.badgeTextColor,
            bubbleBorderColor = int(map["bubbleBorderColor"]),
            bubbleBorderWidth = float(map["bubbleBorderWidth"]) ?: defaults.theme.bubbleBorderWidth,
            bubbleShadowColor = int(map["bubbleShadowColor"]) ?: defaults.theme.bubbleShadowColor,
            closeTintColor = int(map["closeTintColor"]),
            overlayPalette = palette(map["overlayPalette"]) ?: current.theme.overlayPalette,
        )
        val settings = current.copy(
            entryPointLibrary = map["entryPointLibrary"] as? String,
            notificationTitle = map["notificationTitle"] as? String ?: defaults.notificationTitle,
            notificationDescription = map["notificationDescription"] as? String,
            notificationVisibility = enumOr(map["notificationVisibility"], defaults.notificationVisibility),
            contentWidth = int(map["contentWidth"]),
            contentHeight = int(map["contentHeight"]),
            snapEdge = enumOr(map["snapEdge"], defaults.snapEdge),
            snapMargin = float(map["snapMargin"]) ?: defaults.snapMargin,
            persistPosition = map["persistPosition"] == true,
            entranceAnimation = enumOr(map["entranceAnimation"], defaults.entranceAnimation),
            panelAnchor = enumOr(map["panelAnchor"], defaults.panelAnchor),
            debugMode = map["debugMode"] == true,
            autoLaunchOnBackground = map["autoLaunchOnBackground"] == true,
            persistOnAppClose = map["persistOnAppClose"] == true,
            stayReadyInForeground = map["stayReadyInForeground"] == true,
            theme = theme,
            semantics = SemanticsCodec.decode(map["semantics"]),
        )
        return SavedOverlay(entryPoint, settings)
    }

    /** The enum constant named [value], or [fallback] when there is none. */
    inline fun <reified T : Enum<T>> enumOr(value: Any?, fallback: T): T {
        val name = value as? String ?: return fallback
        return enumValues<T>().firstOrNull { it.name == name } ?: fallback
    }

    fun int(value: Any?): Int? = (value as? Number)?.toInt()

    fun float(value: Any?): Float? = (value as? Number)?.toFloat()

    private fun palette(value: Any?): Map<String, Int>? {
        val map = value as? Map<*, *> ?: return null
        return map.entries.mapNotNull { (key, color) ->
            val name = key as? String ?: return@mapNotNull null
            val argb = int(color) ?: return@mapNotNull null
            name to argb
        }.toMap()
    }
}
