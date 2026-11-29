package com.amrogad.paladin.core

import org.json.JSONArray
import org.json.JSONObject
import org.json.JSONTokener
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test
import java.io.File
import java.nio.file.Files

/** Replays the command lists the Rust core answered (core/tests/fixtures.rs in the PC repo) and checks the Kotlin
 *  core gives the same replies, the same view, and reads the files Rust left behind the same way. */
class FixtureReplayTest {
    private val fixtures: List<JSONObject> by lazy {
        val dir = File(javaClass.classLoader!!.getResource("core/settings.json")!!.toURI()).parentFile
        dir.listFiles { f -> f.name.endsWith(".json") }!!.sorted().map { JSONObject(it.readText()) }
    }

    private fun write(dir: File, files: JSONObject) {
        for (name in files.keys()) {
            val f = File(dir, name)
            f.parentFile.mkdirs()
            f.writeText(files.getString(name))
        }
    }

    private fun open(dir: File, fx: JSONObject, now: Long): Commands {
        val defaults = try {
            Settings.fromJson(fx.getJSONObject("defaults"))
        } catch (e: Exception) {
            Settings()
        }
        val store = Store.open(dir, "Redmi Note 14 Pro", defaults, now)
        return try {
            Commands(store, NoteBox.open(File(dir, "box")))
        } catch (e: Exception) {
            Commands(store, null, e.message)
        }
    }

    private fun json(text: String): Any? = try {
        JSONTokener(text).nextValue()
    } catch (e: Exception) {
        null
    }

    private fun keys(o: JSONObject) = o.keys().asSequence().toSet()

    /** Equal as JSON: same keys and values, whatever order the keys come in. */
    private fun same(a: Any?, b: Any?): Boolean = when {
        a is JSONObject && b is JSONObject -> keys(a) == keys(b) && keys(a).all { same(a.opt(it), b.opt(it)) }
        a is JSONArray && b is JSONArray -> a.length() == b.length() && (0 until a.length()).all { same(a.opt(it), b.opt(it)) }
        a is Number && b is Number -> a.toLong() == b.toLong() && a.toDouble() == b.toDouble()
        else -> a == b
    }

    private fun assertSame(where: String, want: String, got: String) {
        val damaged = "That didn't work: the locked notes file is damaged ("
        when {
            // The parser's own words inside the brackets differ between Rust and Kotlin.
            want.startsWith(damaged) -> assertTrue("$where: $got", got.startsWith(damaged) && got.endsWith("), so nothing was changed"))
            (want.startsWith("{") || want.startsWith("[") || want.startsWith("\"")) && json(want) != null ->
                if (!same(json(want), json(got))) fail("$where\n want: $want\n  got: $got")
            else -> assertEquals(where, want, got)
        }
    }

    @Test
    fun replies_and_views_match_the_rust_core() {
        assertTrue(fixtures.size >= 17)
        for (fx in fixtures) {
            val name = fx.getString("name")
            val dir = Files.createTempDirectory("paladin-$name").toFile()
            try {
                write(dir, fx.getJSONObject("start"))
                val steps = fx.getJSONArray("steps")
                val fresh = !File(dir, "meta.json").exists()
                assertEquals("$name: open", fx.getString("open"), if (fresh) "new" else "open")
                val c = open(dir, fx, steps.getJSONObject(0).getLong("at"))
                for (i in 0 until steps.length()) {
                    val s = steps.getJSONObject(i)
                    val got = c.reply(s.getString("cmd"), s.getString("arg"), s.getBoolean("parent"), s.getLong("at"))
                    assertSame("$name step $i (${s.getString("cmd")} '${s.getString("arg")}')", s.getString("reply"), got)
                }
                val end = fx.getLong("end")
                assertSame("$name: final view", fx.getJSONObject("view").toString(), c.reply("view", "", false, end))
                checkFiles(name, dir, fx.getJSONObject("files"))
            } finally {
                dir.deleteRecursively()
            }
        }
    }

    /** The files Kotlin wrote hold what Rust's did (key order aside). */
    private fun checkFiles(name: String, dir: File, rust: JSONObject) {
        for (file in rust.keys()) {
            val want = rust.getString(file)
            val f = File(dir, file)
            assertTrue("$name: Kotlin didn't write $file", f.exists())
            val got = f.readText()
            if (file.endsWith(".jsonl")) {
                val w = want.split('\n')
                val g = got.split('\n')
                assertEquals("$name: lines in $file", w.size, g.size)
                for (i in w.indices) if (w[i].isNotBlank() && !same(json(w[i]), json(g[i]))) fail("$name: $file line $i\n want: ${w[i]}\n  got: ${g[i]}")
            } else if (json(want) != null) {
                if (!same(json(want), json(got))) fail("$name: $file\n want: $want\n  got: $got")
            } else {
                assertEquals("$name: $file", want, got)
            }
        }
        // events.bad is the Kotlin core's own: lines that didn't read, kept aside.
        val extra = dir.walkTopDown().filter { it.isFile }.map { it.relativeTo(dir).invariantSeparatorsPath }.filter { !rust.has(it) && it != "events.bad" }.toList()
        assertEquals("$name: files Rust didn't leave", emptyList<String>(), extra)
    }

    @Test
    fun files_rust_wrote_open_to_the_same_view() {
        for (fx in fixtures) {
            val name = fx.getString("name")
            val dir = Files.createTempDirectory("paladin-open-$name").toFile()
            try {
                write(dir, fx.getJSONObject("files"))
                val end = fx.getLong("end")
                val c = open(dir, fx, end)
                assertSame("$name: view of Rust's files", fx.getJSONObject("view").toString(), c.reply("view", "", false, end))
                val steps = fx.getJSONArray("steps")
                val last = steps.getJSONObject(steps.length() - 1)
                if (last.getString("cmd") == "notes") {
                    assertSame("$name: notes in Rust's files", last.getString("reply"), c.reply("notes", "", false, last.getLong("at")))
                }
            } finally {
                dir.deleteRecursively()
            }
        }
    }
}
