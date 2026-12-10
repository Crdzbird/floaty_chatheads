package ni.devotion.floaty_chatheads.services

/**
 * Chooses which attached plugin instance serves the main app. The first
 * attachment is chosen, and an instance whose engine attaches to an
 * Activity replaces one without an Activity, so a headless engine (a
 * push or background isolate) that starts first does not keep the role.
 * Each call returns the change to apply, or null when nothing changes.
 */
internal class MainEngineElection<T : Any> {
    /** A switch of the main instance from [old] to [new]. */
    data class Change<T>(val old: T?, val new: T?)

    private val withActivity = LinkedHashMap<T, Boolean>()

    /** The instance currently serving the main app. */
    var active: T? = null
        private set

    fun engineAttached(candidate: T): Change<T>? {
        withActivity[candidate] = false
        if (active != null) return null
        return switchTo(candidate)
    }

    fun activityAttached(candidate: T): Change<T>? {
        if (candidate !in withActivity) return null
        withActivity[candidate] = true
        val current = active
        if (current === candidate) return null
        if (current != null && withActivity[current] == true) return null
        return switchTo(candidate)
    }

    fun activityDetached(candidate: T) {
        if (candidate in withActivity) withActivity[candidate] = false
    }

    fun engineDetached(candidate: T): Change<T>? {
        withActivity.remove(candidate)
        if (active !== candidate) return null
        val next = withActivity.entries.firstOrNull { it.value }?.key
        return switchTo(next)
    }

    private fun switchTo(next: T?): Change<T> {
        val change = Change(active, next)
        active = next
        return change
    }
}
