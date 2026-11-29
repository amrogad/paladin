package com.amrogad.paladin.core

import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Test
import java.io.File
import java.nio.file.Files

class NoteBoxTest {
    private val dirs = mutableListOf<File>()

    private fun temp(name: String): File = Files.createTempDirectory("paladin-notes-$name").toFile().also { dirs += it }

    @After
    fun clean() {
        dirs.forEach { it.deleteRecursively() }
    }

    private fun state(b: NoteBox, now: Long, i: Int = 0) = b.list(now).getJSONObject(i).getString("state")

    private fun until(b: NoteBox, now: Long, i: Int = 0) = b.list(now).getJSONObject(i).getLong("until")

    @Test
    fun a_note_opens_only_after_its_wait_and_seals_itself_a_day_later() {
        val b = NoteBox.open(temp("wait"))
        val id = b.seal("Signing key", "cipher", 168, 1000)
        assertEquals("sealed", state(b, 1001))
        assertNull(b.sealedText(id, 1001))
        assertEquals(Note.State.Waiting, b.ask(id, 2000))
        // Asking again doesn't restart the wait.
        assertEquals(Note.State.Waiting, b.ask(id, 3000))
        assertEquals(2000 + 168 * HOUR, until(b, 3000))
        assertNull(b.sealedText(id, 2000 + 168 * HOUR - 1))
        assertEquals("cipher", b.sealedText(id, 2000 + 168 * HOUR))
        assertEquals(2000 + 192 * HOUR, until(b, 2000 + 168 * HOUR))
        assertNull(b.sealedText(id, 2000 + 192 * HOUR))
        assertEquals("sealed", state(b, 2000 + 192 * HOUR))
        // Sealed by itself, so asking starts a fresh wait.
        assertEquals(Note.State.Waiting, b.ask(id, 2000 + 200 * HOUR))
        assertEquals(2000 + 368 * HOUR, until(b, 2000 + 200 * HOUR))
    }

    @Test
    fun closing_stops_the_wait_and_notes_survive_reopening() {
        val dir = temp("close")
        val b = NoteBox.open(dir)
        val id = b.seal("x", "c", 1, 0)
        b.ask(id, 10)
        b.close(id)
        assertNull(b.sealedText(id, 10 + HOUR))
        val again = NoteBox.open(dir)
        assertEquals(1, again.list(0).length())
        assertEquals("sealed", state(again, 0))
    }

    @Test
    fun a_damaged_file_uses_the_backup_and_never_starts_empty() {
        val dir = temp("damaged")
        NoteBox.open(dir).seal("a", "c", 24, 0)
        File(dir, "notes.json").writeText("{broken")
        assertEquals(1, NoteBox.open(dir).list(0).length())
        File(dir, "notes.json.bak").writeText("{broken")
        assertThrows(NoteError::class.java) { NoteBox.open(dir) }
    }

    @Test
    fun a_missing_file_with_a_damaged_backup_starts_empty() {
        val dir = temp("missing")
        File(dir, "notes.json.bak").writeText("{broken")
        assertEquals(0, NoteBox.open(dir).list(0).length())
    }

    @Test
    fun limits() {
        val b = NoteBox.open(temp("limits"))
        assertThrows(NoteError::class.java) { b.seal("", "c", 24, 0) }
        assertThrows(NoteError::class.java) { b.seal("a", "", 24, 0) }
        assertThrows(NoteError::class.java) { b.seal("a", "c", 0, 0) }
        assertThrows(NoteError::class.java) { b.seal("a", "c", 721, 0) }
        assertThrows(NoteError::class.java) { b.seal("x".repeat(61), "c", 24, 0) }
        // Letters count, not UTF-16 units: 60 emoji fit.
        b.seal("🔑".repeat(60), "c", 24, 0)
        assertEquals(168L, NoteBox.parseHours("7d"))
        assertNull(NoteBox.parseHours("never"))
        assertNull(NoteBox.parseHours("off"))
        val id = b.seal("a", "c", 24, 0)
        assertEquals("a", b.delete(id))
        assertThrows(NoteError::class.java) { b.ask(id, 0) }
    }
}
