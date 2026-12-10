package ni.devotion.floaty_chatheads.floating_chathead.spring

/**
 * Drives a [SpringSystem]: while started it calls the frame callback it
 * was built with once per frame, with the seconds since the last call.
 */
internal interface FrameLooper {
    /** Starts calling the frame callback; does nothing when already started. */
    fun start()

    /** Stops calling the frame callback. */
    fun stop()
}
