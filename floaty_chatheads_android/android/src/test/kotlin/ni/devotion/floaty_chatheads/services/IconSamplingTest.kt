package ni.devotion.floaty_chatheads.services

import org.junit.jupiter.api.Test
import kotlin.test.assertEquals

class IconSamplingTest {

    @Test
    fun smallImagesAreNotSampled() {
        assertEquals(1, IconSampling.sampleSize(100, 100, 192))
        assertEquals(1, IconSampling.sampleSize(192, 192, 192))
    }

    @Test
    fun largeImagesKeepBothSidesAtOrAboveTheTarget() {
        assertEquals(4, IconSampling.sampleSize(1024, 1024, 192))
        assertEquals(2, IconSampling.sampleSize(384, 384, 192))
        assertEquals(2, IconSampling.sampleSize(4000, 500, 192))
    }

    @Test
    fun unknownSizesAreNotSampled() {
        assertEquals(1, IconSampling.sampleSize(-1, -1, 192))
        assertEquals(1, IconSampling.sampleSize(1024, 1024, 0))
    }
}
