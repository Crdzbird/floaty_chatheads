package ni.devotion.floaty_chatheads.utils

/** Which screen edge(s) the chathead snaps to. */
enum class SnapEdge { BOTH, LEFT, RIGHT, NONE }

/** Entrance animation style. */
enum class EntranceAnimation { NONE, POP, SLIDE_FROM_EDGE, FADE }

/** Where the expanded content panel is anchored relative to the bubble. */
enum class PanelAnchor { BELOW, ABOVE, AUTO }

/** Lock-screen visibility of the foreground-service notification. */
enum class NotificationVisibility { PUBLIC, SECRET, PRIVATE }
