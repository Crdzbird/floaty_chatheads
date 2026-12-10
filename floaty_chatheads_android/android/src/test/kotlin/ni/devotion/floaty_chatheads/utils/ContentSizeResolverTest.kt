package ni.devotion.floaty_chatheads.utils

import android.view.ViewGroup
import kotlin.test.assertEquals
import org.junit.jupiter.api.Test

class ContentSizeResolverTest {
    private val dp = { value: Int -> value * 3 }

    @Test
    fun mapsDartSizesToLayoutSizes() {
        assertEquals(ViewGroup.LayoutParams.WRAP_CONTENT, ContentSizeResolver.resolve(null, 2000, dp))
        assertEquals(1000, ContentSizeResolver.resolve(-2, 2000, dp))
        assertEquals(ViewGroup.LayoutParams.MATCH_PARENT, ContentSizeResolver.resolve(-1, 2000, dp))
        assertEquals(ViewGroup.LayoutParams.MATCH_PARENT, ContentSizeResolver.resolve(0, 2000, dp))
        assertEquals(300, ContentSizeResolver.resolve(100, 2000, dp))
    }
}
