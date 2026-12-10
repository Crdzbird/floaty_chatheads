package ni.devotion.floaty_chatheads.floating_chathead.spring

/** [SpringListener] that records the name of every callback in order. */
internal class RecordingListener : SpringListener {
    val events = ArrayList<String>()

    override fun onSpringUpdate(spring: Spring) {
        events.add("update")
    }

    override fun onSpringAtRest(spring: Spring) {
        events.add("atRest")
    }

    override fun onSpringActivate(spring: Spring) {
        events.add("activate")
    }

    override fun onSpringEndStateChange(spring: Spring) {
        events.add("end")
    }
}
