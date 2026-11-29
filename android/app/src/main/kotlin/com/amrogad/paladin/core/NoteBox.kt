package com.amrogad.paladin.core

import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileNotFoundException

/** Locked notes: short texts the person seals away, each with its own wait. Sealing is instant; reading one means
 *  asking, waiting out the note's wait, and then it stays readable for a day before sealing itself again. Passes
 *  and pauses never open a note. Notes stay on the device that sealed them and never sync.
 *
 *  The text arrives already encrypted by the phone's keystore, so this file only ever holds sealed text and the
 *  times around it. */
class NoteError(message: String) : Exception(message)

class Note(val id: Long, val title: String, val sealed: String, val hours: Long, val made: Long, var asked: Long?) {
    enum class State { Sealed, Waiting, Open }

    fun ready(): Long? = asked?.let { it + hours * HOUR }

    fun state(now: Long): State {
        val r = ready() ?: return State.Sealed
        return when {
            now < r -> State.Waiting
            now < r + OPEN_HOURS * HOUR -> State.Open
            else -> State.Sealed
        }
    }

    fun toJson(): JSONObject = JSONObject().put("id", id).put("title", title).put("sealed", sealed).put("hours", hours)
        .put("made", made).put("asked", asked ?: JSONObject.NULL)

    companion object {
        /** The shortest and longest wait a note can have, in hours. */
        const val MIN_HOURS = 1L
        const val MAX_HOURS = RULE_MAX_HOURS
        /** How long a note stays readable once its wait is over, before it seals itself again. */
        const val OPEN_HOURS = 24L
        const val MAX_TITLE = 60
        const val MAX_NOTES = 50

        fun fromJson(o: JSONObject) =
            Note(o.unsigned("id", 0xFFFF_FFFFL), o.text("title"), o.text("sealed"), o.long("hours"), o.long("made"), o.longOrNull("asked"))
    }
}

class NoteBox private constructor(private val path: File, private var next: Long, private val notes: MutableList<Note>) {

    private fun save() {
        val o = JSONObject().put("next", next).put("notes", JSONArray().also { a -> notes.forEach { a.put(it.toJson()) } })
        val bytes = o.toString(2).toByteArray()
        writeAtomic(path, bytes)
        writeAtomic(File(path.parentFile, "notes.json.bak"), bytes)
    }

    private fun get(id: Long): Note = notes.firstOrNull { it.id == id } ?: throw NoteError("there's no note $id")

    /** Everything a device shows for each note, but the text. `until`: when a waiting note opens, or an open one
     *  seals again (0 when sealed). */
    fun list(now: Long): JSONArray {
        val out = JSONArray()
        for (n in notes) {
            val state = n.state(now)
            val r = n.ready()
            val until = when {
                state == Note.State.Waiting && r != null -> r
                state == Note.State.Open && r != null -> r + Note.OPEN_HOURS * HOUR
                else -> 0
            }
            val asked = if (state == Note.State.Sealed) 0 else n.asked ?: 0
            out.put(JSONObject().put("id", n.id).put("title", n.title).put("hours", n.hours).put("made", n.made)
                .put("state", state.name.lowercase()).put("until", until).put("asked", asked))
        }
        return out
    }

    /** Seals a new note. `sealed` is the text already encrypted by the device. */
    fun seal(title: String, sealed: String, hours: Long, now: Long): Long {
        val t = title.trim()
        if (t.isEmpty() || t.codePointCount(0, t.length) > Note.MAX_TITLE) throw NoteError("a note needs a name of 1 to ${Note.MAX_TITLE} letters")
        if (sealed.isEmpty()) throw NoteError("a note needs some text")
        if (hours !in Note.MIN_HOURS..Note.MAX_HOURS) throw NoteError("a note waits 1 hour to 30 days")
        if (notes.size >= Note.MAX_NOTES) throw NoteError("the box holds ${Note.MAX_NOTES} notes at most")
        val before = next
        next += 1
        notes += Note(next, t, sealed, hours, now, null)
        try {
            save()
        } catch (e: Exception) {
            next = before
            notes.removeAt(notes.size - 1)
            throw e
        }
        return next
    }

    /** Starts the wait for reading a note. Asking again while it waits or is open changes nothing. */
    fun ask(id: Long, now: Long): Note.State {
        val n = get(id)
        val state = n.state(now)
        if (state != Note.State.Sealed) return state
        val old = n.asked
        n.asked = now
        try {
            save()
        } catch (e: Exception) {
            n.asked = old
            throw e
        }
        return Note.State.Waiting
    }

    /** Stops a wait, or seals an open note again. */
    fun close(id: Long) {
        val n = get(id)
        val old = n.asked ?: return
        n.asked = null
        try {
            save()
        } catch (e: Exception) {
            n.asked = old
            throw e
        }
    }

    /** The encrypted text, only while the note is open. */
    fun sealedText(id: Long, now: Long): String? {
        val n = get(id)
        return if (n.state(now) == Note.State.Open) n.sealed else null
    }

    /** Deletes a note for good. It doesn't open it, so it doesn't wait. */
    fun delete(id: Long): String {
        val n = get(id)
        val i = notes.indexOf(n)
        notes.removeAt(i)
        try {
            save()
        } catch (e: Exception) {
            notes.add(i, n)
            throw e
        }
        return n.title
    }

    fun isEmpty() = notes.isEmpty()

    companion object {
        private class Loaded(val next: Long, val notes: MutableList<Note>)

        /** Null when the file isn't there. Throws when it can't be read or isn't a box. */
        private fun read(f: File): Loaded? {
            val bytes = try {
                f.readBytes()
            } catch (e: FileNotFoundException) {
                if (!f.exists()) return null
                throw e
            }
            val o = parseObject(String(bytes, Charsets.UTF_8))
            val list = o.array("notes")
            val notes = MutableList(list.length()) { Note.fromJson(list.opt(it) as? JSONObject ?: throw BadData("a note isn't an object")) }
            return Loaded(o.unsigned("next", 0xFFFF_FFFFL), notes)
        }

        /** Opens `notes.json` in `dir`. A damaged file falls back to its backup copy; when both are unreadable it
         *  refuses to open, so a save can never write an empty box over notes that are still there. */
        fun open(dir: File): NoteBox {
            dir.mkdirs()
            val path = File(dir, "notes.json")
            val bak = File(dir, "notes.json.bak")
            val loaded = try {
                read(path) ?: try {
                    read(bak)
                } catch (e: Exception) {
                    null
                } ?: Loaded(0, mutableListOf())
            } catch (e: Exception) {
                val backup = try {
                    read(bak)
                } catch (e2: Exception) {
                    null
                }
                backup ?: throw NoteError("the locked notes file is damaged (${e.message}), so nothing was changed")
            }
            return NoteBox(path, loaded.next, loaded.notes)
        }

        /** "7d", "36h", "36" (hours) as a note's wait. */
        fun parseHours(s: String): Long? = Words.parseWait(s)?.takeIf { it in Note.MIN_HOURS..Note.MAX_HOURS }
    }
}
