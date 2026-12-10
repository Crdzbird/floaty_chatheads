package ni.devotion.floaty_chatheads.services

import kotlin.test.assertEquals
import kotlin.test.assertNull
import org.junit.jupiter.api.Test

class MainEngineElectionTest {
    @Test
    fun firstAttachmentServesTheMainApp() {
        val election = MainEngineElection<String>()
        assertEquals(MainEngineElection.Change(null, "ui"), election.engineAttached("ui"))
        assertNull(election.engineAttached("worker"))
        assertEquals("ui", election.active)
    }

    @Test
    fun anEngineWithAnActivityReplacesAHeadlessOne() {
        val election = MainEngineElection<String>()
        election.engineAttached("push")
        election.engineAttached("ui")
        assertEquals(MainEngineElection.Change("push", "ui"), election.activityAttached("ui"))
        assertEquals("ui", election.active)
    }

    @Test
    fun anEngineWithAnActivityKeepsTheRole() {
        val election = MainEngineElection<String>()
        election.engineAttached("ui")
        election.activityAttached("ui")
        election.engineAttached("second")
        assertNull(election.activityAttached("second"))
        assertEquals("ui", election.active)
    }

    @Test
    fun aRotationKeepsTheRole() {
        val election = MainEngineElection<String>()
        election.engineAttached("ui")
        election.activityAttached("ui")
        election.activityDetached("ui")
        assertNull(election.activityAttached("ui"))
        assertEquals("ui", election.active)
    }

    @Test
    fun detachingTheMainEnginePromotesOneWithAnActivity() {
        val election = MainEngineElection<String>()
        election.engineAttached("ui")
        election.activityAttached("ui")
        election.engineAttached("headless")
        election.engineAttached("other")
        election.activityAttached("other")
        assertEquals(MainEngineElection.Change("ui", "other"), election.engineDetached("ui"))
    }

    @Test
    fun detachingTheMainEngineLeavesNoneWithoutAnActivity() {
        val election = MainEngineElection<String>()
        election.engineAttached("ui")
        election.engineAttached("headless")
        assertEquals(MainEngineElection.Change("ui", null), election.engineDetached("ui"))
        assertNull(election.active)
    }

    @Test
    fun unknownInstancesAreIgnored() {
        val election = MainEngineElection<String>()
        assertNull(election.activityAttached("overlay"))
        assertNull(election.engineDetached("overlay"))
    }
}
