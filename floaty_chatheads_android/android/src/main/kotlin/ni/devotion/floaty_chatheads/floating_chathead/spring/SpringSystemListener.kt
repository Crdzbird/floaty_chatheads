package ni.devotion.floaty_chatheads.floating_chathead.spring

/** Hooks run once per frame around advancing every active spring of a [SpringSystem]. */
interface SpringSystemListener {
    /** Runs before the active springs advance. */
    fun onBeforeIntegrate(springSystem: SpringSystem)

    /** Runs after every active spring advanced and notified its listeners. */
    fun onAfterIntegrate(springSystem: SpringSystem)
}
