package ni.devotion.floaty_chatheads.floating_chathead.spring

import org.junit.jupiter.api.Test
import kotlin.test.assertEquals

class SpringConfigTest {
    private val tolerance = 1e-9

    private fun assertConfig(tension: Double, friction: Double, config: SpringConfig) {
        assertEquals(tension, config.tension, tolerance)
        assertEquals(friction, config.friction, tolerance)
    }

    @Test
    fun origamiValuesConvertLinearly() {
        assertConfig(302.6, 23.5, SpringConfig.fromOrigamiTensionAndFriction(60.0, 7.5))
    }

    @Test
    fun zeroOrigamiTensionStaysZero() {
        assertConfig(0.0, 16.0, SpringConfig.fromOrigamiTensionAndFriction(0.0, 5.0))
    }

    @Test
    fun defaultConfigIsOrigamiFortySeven() {
        assertConfig(230.2, 22.0, SpringConfig.defaultConfig)
    }

    @Test
    fun bouncinessEightSpeedForty() {
        assertConfig(936.8452941176471, 37.94589253771446, SpringConfig.fromBouncinessAndSpeed(8.0, 40.0))
    }

    @Test
    fun bouncinessSevenSpeedTwentyFive() {
        assertConfig(618.2320588235294, 34.39346876552855, SpringConfig.fromBouncinessAndSpeed(7.0, 25.0))
    }

    @Test
    fun bouncinessThreeSpeedThree() {
        assertConfig(150.93264705882353, 18.65630063139919, SpringConfig.fromBouncinessAndSpeed(3.0, 3.0))
    }

    @Test
    fun bouncinessFiveSpeedForty() {
        assertConfig(936.8452941176471, 44.64518494531481, SpringConfig.fromBouncinessAndSpeed(5.0, 40.0))
    }

    @Test
    fun noBounceFrictionPicksTheCubicByTension() {
        assertEquals(1.28 + 0.64 * 10 - 0.031 * 100 + 0.0007 * 1000, BouncyConversion.noBounceFriction(10.0), tolerance)
        assertEquals(2.0 + 0.36 * 30 - 0.006 * 900 + 0.000044 * 27000, BouncyConversion.noBounceFriction(30.0), tolerance)
        assertEquals(5.84 + 0.1078 * 100 - 0.000332 * 10000 + 0.00000045 * 1e6, BouncyConversion.noBounceFriction(100.0), tolerance)
    }
}
