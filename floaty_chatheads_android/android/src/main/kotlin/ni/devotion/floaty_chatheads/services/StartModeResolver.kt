package ni.devotion.floaty_chatheads.services

/** How a new overlay service gets its engine when it is created. */
internal sealed interface StartMode {
    /** A cached engine exists (show, prewarm or kept warm); relay through it. */
    data object ReuseExistingEngine : StartMode

    /** The plugin is alive and set the settings; start the engine and connect the main app. */
    data class StartForActivePlugin(val entryPoint: String) : StartMode

    /**
     * No engine and no live plugin, but the settings are already set, for
     * example after an async start race; start without restoring the
     * saved settings, which would replace live values with stale ones.
     */
    data class StartFromExistingConfig(val entryPoint: String) : StartMode

    /** Cold restart after app death: restore the saved settings, then start. */
    data object RestoreAfterDeath : StartMode

    /** Nothing to start from. */
    data object NoSavedConfig : StartMode
}

/** Pure choice of the [StartMode] of a new overlay service. */
internal object StartModeResolver {
    fun resolve(
        hasCachedEngine: Boolean,
        pluginActive: Boolean,
        savedEntryPoint: String?,
        settingsPopulated: Boolean,
    ): StartMode {
        if (hasCachedEngine) return StartMode.ReuseExistingEngine
        if (!pluginActive && !settingsPopulated) return StartMode.RestoreAfterDeath
        val entryPoint = savedEntryPoint ?: return StartMode.NoSavedConfig
        if (pluginActive) return StartMode.StartForActivePlugin(entryPoint)
        return StartMode.StartFromExistingConfig(entryPoint)
    }
}
