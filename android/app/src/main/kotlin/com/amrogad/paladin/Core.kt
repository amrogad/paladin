package com.amrogad.paladin

import android.content.Context
import android.os.Build
import com.amrogad.paladin.core.Clock
import com.amrogad.paladin.core.Commands
import com.amrogad.paladin.core.Engine
import com.amrogad.paladin.core.NoteBox
import com.amrogad.paladin.core.Settings
import com.amrogad.paladin.core.Store
import org.json.JSONObject
import java.io.File
import java.util.TimeZone
import java.util.concurrent.atomic.AtomicBoolean

/** The shared rules (passes, time lock, pause), the locked notes and Wi-Fi sync with paired devices. */
object Core {
    private class App(val commands: Commands, val engine: Engine, val changed: AtomicBoolean)

    @Volatile private var app: App? = null

    /** Opens the core once per process. A brand-new store starts from this phone's current rules. */
    @Synchronized
    fun ensureOpen(c: Context) {
        if (app != null) return
        val r = Rules.load(c)
        val p = Guard.prefs(c)
        val defaults = Settings(
            passesPerWeek = r.passesPerWeek.toLong(),
            passMinutes = r.passMinutes.toLong(),
            delayMinutes = r.delayMinutes.toLong(),
            siteFilter = r.dnsFilter,
            timeZone = TimeZone.getDefault().id,
            // A new phone's week starts Monday 00:00 in its own zone; an existing group keeps its own.
            weekDay = (r.weekStart / 24).toLong(),
            weekHour = (r.weekStart % 24).toLong(),
        )
        val name = "${Build.MANUFACTURER} ${Build.MODEL}".trim()
        if (open(c.filesDir, name, defaults) == "new") {
            // Bring a pass that was running before the update along.
            call("import-pass", (p.getLong("pass_until", 0) / 1000).toString(), true)
            if (p.getBoolean("paused", false)) call("pause", "", true)
        }
    }

    /** "new" for a brand-new store, "open" for one already there, "error: ..." when it can't be opened. Data that
     *  can't be read never turns into a fresh store: the core stays shut and Paladin counts as on. */
    @Synchronized
    internal fun open(files: File, name: String, defaults: Settings): String {
        if (app != null) return "open"
        val dir = File(files, "shared")
        return try {
            backUpOnce(files)
            val fresh = !File(dir, "meta.json").exists()
            val store = Store.open(dir, name, defaults, Clock.now())
            // The phone's clock can be set back; time never shows earlier than the history it has already seen.
            store.events.maxOfOrNull { it.at }?.let { Clock.raiseFloor(it) }
            val changed = AtomicBoolean(false)
            val (notes, notesError) = try {
                NoteBox.open(File(dir, "box")) to null
            } catch (e: Exception) {
                null to (e.message ?: "the locked notes couldn't be opened")
            }
            val engine = Engine.start(store) { changed.set(true) }
            app = App(Commands(store, notes, notesError), engine, changed)
            if (fresh) "new" else "open"
        } catch (e: Exception) {
            "error: ${e.message}"
        }
    }

    /** The Rust core's files, copied once before this core writes anything, so the update can't lose them. A store
     *  this core made itself (marked by `shared-kotlin`) has nothing to keep. */
    private fun backUpOnce(files: File) {
        val from = File(files, "shared")
        val to = File(files, "shared-rust-backup")
        val mark = File(files, "shared-kotlin")
        if (mark.exists()) return
        if (from.isDirectory && !to.exists()) {
            val tmp = File(files, "shared-rust-backup.tmp")
            tmp.deleteRecursively()
            if (!from.copyRecursively(tmp, overwrite = true) || !tmp.renameTo(to)) {
                tmp.deleteRecursively()
                throw java.io.IOException("couldn't keep a copy of the shared rules before updating them")
            }
        }
        mark.createNewFile()
    }

    /** True once since the last call whenever another device sent new events. */
    fun changed(): Boolean = app?.changed?.getAndSet(false) ?: false

    private fun call(cmd: String, arg: String, parentOk: Boolean): String {
        val a = app ?: return "Paladin's core isn't open."
        return when (cmd) {
            "pair", "offers", "join", "unpair" -> try {
                wifi(a.engine, cmd, arg)
            } catch (e: Exception) {
                "That didn't work: ${e.message ?: "the core hit an error"}"
            }
            else -> a.commands.reply(cmd, arg, parentOk, Clock.now()) { a.engine.peers() }
        }
    }

    private fun wifi(engine: Engine, cmd: String, arg: String): String {
        val w = arg.trim().split(Regex("\\s+"))
        return when (cmd) {
            "pair" -> engine.offerPairing()
            "offers" -> engine.offers().toString()
            "join" -> {
                val port = w.getOrNull(1)?.toIntOrNull()?.takeIf { it in 0..65535 }
                if (w.size >= 3 && port != null) engine.join(w[0], port, w[2]) else "Give the address, port and code."
            }
            else -> {
                engine.unpair()
                "This device stopped syncing. Its rules stay as they are."
            }
        }
    }

    fun run(c: Context, cmd: String, arg: String = "", parentOk: Boolean = false): String {
        return try {
            ensureOpen(c)
            call(cmd, arg, parentOk)
        } catch (e: Throwable) {
            "Paladin's shared rules didn't answer. Nothing was changed."
        }
    }

    /** The shared rules. If the core can't answer, protection counts as on with the phone's own settings,
     *  so a broken store never switches anything off or crashes the guard. */
    fun view(c: Context): JSONObject = try {
        JSONObject(run(c, "view"))
    } catch (e: Throwable) {
        val r = Rules.load(c)
        JSONObject()
            .put("settings", JSONObject().put("passes_per_week", r.passesPerWeek).put("pass_minutes", r.passMinutes)
                .put("delay_minutes", maxOf(r.delayMinutes, 24 * 60)).put("site_filter", true))
            .put("passesLeft", 0).put("passUntil", 0).put("paused", false).put("off", false)
            .put("paired", false).put("peers", 0).put("devices", org.json.JSONArray()).put("requests", org.json.JSONArray())
            .put("broken", true)
    }

    fun broken(c: Context): Boolean = view(c).optBoolean("broken", false)
}
