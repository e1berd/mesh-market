package tech.hammerhead.mesh_market

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class MainActivityTest {
    @Test
    fun `builds primary storage document id without replacing path separators`() {
        assertEquals(
            "primary:Download/Mesh Market/photos",
            externalStorageDocumentId(
                "/storage/emulated/0/Download/Mesh Market/photos"
            )
        )
    }

    @Test
    fun `builds primary storage root document id`() {
        assertEquals("primary:", externalStorageDocumentId("/storage/emulated/0/"))
    }

    @Test
    fun `rejects paths outside primary shared storage`() {
        assertNull(externalStorageDocumentId("/data/user/0/mesh-market"))
        assertNull(externalStorageDocumentId("/storage/emulated/01/not-primary"))
    }
}
