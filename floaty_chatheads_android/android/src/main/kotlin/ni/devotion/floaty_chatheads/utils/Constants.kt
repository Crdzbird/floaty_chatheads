package ni.devotion.floaty_chatheads.utils

internal object Constants {
    const val OVERLAY_ENGINE_CACHE_TAG = "floaty_chathead_overlay_engine"
    const val MESSENGER_TAG = "ni.devotion.floaty_head/messenger"
    const val NOTIFICATION_CHANNEL_ID = "FloatyChatheadServiceChannel"
    const val NOTIFICATION_ID = 4580

    /** SharedPreferences file used to restore the overlay after app death. */
    const val PREFS_NAME = "floaty_chatheads_prefs"

    /** The saved entry point and settings, as one JSON object. */
    const val PREF_OVERLAY_SETTINGS = "overlay_settings"

    /** Keys written field by field by 3.2.0 and earlier; only read now. */
    const val PREF_ENTRY_POINT = "entry_point"
    const val PREF_ENTRY_POINT_LIBRARY = "entry_point_library"
    const val PREF_NOTIFICATION_VISIBILITY = "notification_visibility"
    const val PREF_CONTENT_WIDTH = "content_width"
    const val PREF_CONTENT_HEIGHT = "content_height"
    const val PREF_SNAP_EDGE = "snap_edge"
    const val PREF_SNAP_MARGIN = "snap_margin"
    const val PREF_PERSIST_POSITION = "persist_position"
    const val PREF_ENTRANCE_ANIMATION = "entrance_animation"
    const val PREF_PANEL_ANCHOR = "panel_anchor"
    const val PREF_DEBUG_MODE = "debug_mode"
    const val PREF_NOTIFICATION_TITLE = "notification_title"
    const val PREF_NOTIFICATION_DESCRIPTION = "notification_description"
    const val PREF_BADGE_COLOR = "badge_color"
    const val PREF_BADGE_TEXT_COLOR = "badge_text_color"
    const val PREF_BUBBLE_BORDER_COLOR = "bubble_border_color"
    const val PREF_BUBBLE_BORDER_WIDTH = "bubble_border_width"
    const val PREF_BUBBLE_SHADOW_COLOR = "bubble_shadow_color"
    const val PREF_CLOSE_TINT_COLOR = "close_tint_color"
    const val PREF_OVERLAY_PALETTE = "overlay_palette"
    const val PREF_AUTO_LAUNCH_ON_BACKGROUND = "auto_launch_on_background"
    const val PREF_PERSIST_ON_APP_CLOSE = "persist_on_app_close"
    const val PREF_HAS_SAVED_CONFIG = "has_saved_config"

    /** Connection state prefix for the Dart channel. */
    const val CONNECTION_PREFIX = "_floaty_connection"

    /** Envelope key FloatyChannel uses to tell system messages from user data. */
    const val SYSTEM_ENVELOPE = "__floaty__"
    const val THEME_PREFIX = "_floaty_theme"
    const val CLOSED_PREFIX = "_floaty_closed"

    /** Announcement that an overlay isolate listens for messages. */
    const val READY_PREFIX = "_floaty_ready"

    /** Reply the overlay isolate sends to a readiness ping once it is listening. */
    const val PONG = "_floaty_pong"

    /** Service Intent extras that let the service start the overlay engine itself. */
    const val EXTRA_ENTRY_POINT = "ni.devotion.floaty_chatheads.extra.ENTRY_POINT"
    const val EXTRA_ENTRY_POINT_LIBRARY = "ni.devotion.floaty_chatheads.extra.ENTRY_POINT_LIBRARY"
}
