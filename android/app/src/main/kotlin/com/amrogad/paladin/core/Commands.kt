package com.amrogad.paladin.core

import org.json.JSONArray
import org.json.JSONObject
import org.json.JSONTokener

/** The phone's commands against the shared rules and the locked notes, apart from the Wi-Fi ones.
 *  `notes` is null when the notes file couldn't be read, with `notesError` saying why. */
class Commands(val store: Store, private val notes: NoteBox?, private val notesError: String? = null) {

    /** Runs one command and returns its answer: plain text, or JSON for "view", "notes" and "note-ask".
     *  Never throws: anything that goes wrong comes back as a "That didn't work" line. */
    fun reply(cmd: String, arg: String, parentOk: Boolean, now: Long, devices: () -> JSONArray = { JSONArray() }): String = try {
        run(cmd, arg, parentOk, now, devices)
    } catch (e: Exception) {
        "That didn't work: ${e.message ?: "the core hit an error"}"
    } catch (e: Throwable) {
        "That didn't work: the core hit an error"
    }

    private fun run(cmd: String, arg: String, parentOk: Boolean, now: Long, devices: () -> JSONArray): String {
        val w = words(arg)
        return when {
            cmd == "view" -> {
                val list = devices()
                synchronized(store) { view(now, list) }
            }
            cmd == "pass" -> synchronized(store) { store.startPass(now, parentOk) }
            cmd == "resume" -> synchronized(store) { store.resume(now) }
            cmd == "set" -> if (w.size >= 2) synchronized(store) { store.change(w[0], w[1], now, parentOk) } else "Give a setting and a value."
            cmd == "pause" -> synchronized(store) { store.askPause(now, parentOk) }
            cmd == "rule-loosens" -> if (w.size >= 2 && !synchronized(store) { store.ruleLoosens(w[0], w[1], now) }) "no" else "yes"
            cmd == "go" -> synchronized(store) { store.go(arg, now) } ?: "No such request."
            cmd == "cancel" -> synchronized(store) { store.cancel(arg, now) } ?: "No such request."
            // Brings an older phone's pass that's still running into the shared rules, once.
            cmd == "import-pass" -> {
                val until = wholeNumber(arg.trim()) ?: 0
                if (until > now) synchronized(store) { store.append(Kind.Pass(store.view(now).weekId(now), until), now) }
                "ok"
            }
            cmd.startsWith("note") -> notes(cmd, arg, now)
            else -> "Unknown command '$cmd'."
        }
    }

    private fun view(now: Long, devices: JSONArray): String {
        val v = store.view(now)
        val me = store.meta.device
        val peers = store.events.mapTo(HashSet()) { it.device }.count { it != me }
        val requests = JSONArray()
        for (r in v.requests) requests.put(JSONObject().put("id", r.short).put("what", r.what).put("ready", r.ready).put("auto", r.auto))
        return JSONObject()
            .put("settings", v.settings.toJson())
            .put("passesLeft", v.passesLeft(now))
            .put("passUntil", v.passUntil)
            .put("paused", v.paused)
            .put("off", v.protectionOff(now))
            .put("nextReset", v.nextWeekStart(now))
            .put("paired", store.meta.groupKey != null)
            .put("peers", peers)
            .put("devices", devices)
            .put("requests", requests)
            .toString()
    }

    /** Locked notes. The text arrives and leaves encrypted by the phone's keystore; this side only keeps the times. */
    private fun notes(cmd: String, arg: String, now: Long): String {
        val b = notes ?: throw NoteError(notesError ?: "the locked notes couldn't be opened")
        return synchronized(b) {
            fun id(): Long = arg.trim().let { s -> wholeNumber(s)?.takeIf { !s.startsWith('-') && it in 0..0xFFFF_FFFFL } } ?: throw NoteError("no such note")
            when (cmd) {
                "notes" -> b.list(now).toString()
                "note-seal" -> {
                    val v = JSONTokener(arg).nextValue() as? JSONObject ?: JSONObject()
                    val hours = when (val h = v.opt("hours")) {
                        is Int -> h.toLong()
                        is Long -> h
                        else -> 0L
                    }
                    b.seal(v.opt("title") as? String ?: "", v.opt("sealed") as? String ?: "", hours, now).toString()
                }
                "note-ask" -> JSONObject.quote(b.ask(id(), now).name.lowercase())
                "note-close" -> {
                    b.close(id())
                    "ok"
                }
                "note-text" -> b.sealedText(id(), now) ?: ""
                "note-delete" -> b.delete(id())
                else -> "Unknown command '$cmd'."
            }
        }
    }
}
