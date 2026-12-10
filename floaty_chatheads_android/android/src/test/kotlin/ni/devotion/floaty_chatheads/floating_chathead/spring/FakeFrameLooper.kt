package ni.devotion.floaty_chatheads.floating_chathead.spring

/** [FrameLooper] for tests: records starts and stops, frames are run by hand. */
internal class FakeFrameLooper : FrameLooper {
    var running = false
        private set
    var starts = 0
        private set
    var stops = 0
        private set

    override fun start() {
        if (running) return
        running = true
        starts++
    }

    override fun stop() {
        running = false
        stops++
    }
}
