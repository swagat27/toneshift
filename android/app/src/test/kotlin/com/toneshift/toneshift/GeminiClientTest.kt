package com.toneshift.toneshift

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class GeminiClientTest {

    @Test
    fun splitCustomInstructionExtractsTrailingInstruction() {
        val (draft, custom) = GeminiClient.splitCustomInstruction("hey can we push meeting to 4pm // make it polite")
        assertEquals("hey can we push meeting to 4pm", draft)
        assertEquals("make it polite", custom)
    }

    @Test
    fun splitCustomInstructionIgnoresUrls() {
        val raw = "Check https://example.com/path for details"
        val (draft, custom) = GeminiClient.splitCustomInstruction(raw)
        assertEquals(raw, draft)
        assertNull(custom)
    }

    @Test
    fun splitCustomInstructionIgnoresEmptyBeforeOrAfter() {
        val onlySuffix = "// polite"
        val (d1, c1) = GeminiClient.splitCustomInstruction(onlySuffix)
        assertEquals(onlySuffix, d1)
        assertNull(c1)

        val trailingSlashes = "hello world //"
        val (d2, c2) = GeminiClient.splitCustomInstruction(trailingSlashes)
        assertEquals(trailingSlashes, d2)
        assertNull(c2)
    }

    @Test
    fun presetsJsonRoundTripPreservesFields() {
        val input = listOf(
            SecureStore.Preset("shorten", "Shorten", "Make it concise."),
            SecureStore.Preset("formal", "Formal", "Make it professional.")
        )
        val json = SecureStore.presetsToJson(input)
        val parsed = SecureStore.presetsFromJson(json)
        assertEquals(input, parsed)
        assertEquals(emptyList<SecureStore.Preset>(), SecureStore.presetsFromJson("[]"))
    }
}
