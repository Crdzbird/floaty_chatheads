package ni.devotion.floaty_chatheads.floating_chathead.spring

/** Builds spring systems driven by hand for tests. */
internal object TestSprings {
    const val FRAME = 1.0 / 60.0

    /** Returns a system whose frames are run by hand, started and stopped through [looper]. */
    fun system(looper: FakeFrameLooper): SpringSystem = SpringSystem { looper }

    /** Advances [system] frame by frame until idle; returns the frames run. */
    fun runUntilIdle(system: SpringSystem, maxFrames: Int = 1000): Int {
        var frames = 0
        while (!system.isIdle && frames < maxFrames) {
            system.advance(FRAME)
            frames++
        }
        return frames
    }
}
