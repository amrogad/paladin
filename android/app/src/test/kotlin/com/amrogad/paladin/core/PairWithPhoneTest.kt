package com.amrogad.paladin.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Assume.assumeTrue
import org.junit.Test
import java.net.InetAddress
import java.nio.file.Files

/** Pairs with a real phone or emulator that's showing a code, to check the release build end to end.
 *  Skipped unless PALADIN_PAIR is set to "host port code" (with `adb forward tcp:48763 tcp:48763` for an emulator). */
class PairWithPhoneTest {
    @Test
    fun pairs_with_a_phone_showing_a_code() {
        val target = System.getenv("PALADIN_PAIR")?.split(" ")
        assumeTrue(target != null && target.size == 3)
        val dir = Files.createTempDirectory("paladin-pair-phone").toFile()
        try {
            val store = Store.open(dir, "test pc", Settings(), Clock.now())
            val reply = Engine.offline(store).join(target!![0], target[1].toInt(), target[2])
            println(reply)
            assertTrue(reply, reply.startsWith("Paired"))
            assertTrue(store.events.size > 1)
        } finally {
            dir.deleteRecursively()
        }
    }

    /** Plays a parent's phone for a child's phone showing a code: pairs, blocks a site on it, and reads its report.
     *  Skipped unless PALADIN_CHILD is set to "host pairPort syncPort code" (with `adb forward` for both ports). */
    @Test
    fun manages_a_childs_phone_showing_a_code() {
        val target = System.getenv("PALADIN_CHILD")?.split(" ")
        assumeTrue(target != null && target.size == 4)
        val dir = Files.createTempDirectory("paladin-parent").toFile()
        val kids = Files.createTempDirectory("paladin-parent-kids").toFile()
        try {
            val store = Store.open(dir, "test parent", Settings(), Clock.now())
            val engine = Engine.offline(store, kids, { Role.PARENT }, { false })
            val reply = engine.join(target!![0], target[1].toInt(), target[3])
            println(reply)
            assertTrue(reply, reply.startsWith("Paired. You now manage"))
            val group = engine.kidGroups().single()
            val copy = engine.kid(group)!!
            copy.change("rule:site:example.org", "never", Clock.now(), true)
            engine.syncWith(InetAddress.getByName(target[0]), target[2].toInt(), copy)
            val report = engine.report(group)
            println("report: $report")
            assertTrue("the child's phone sent its apps", (report?.optJSONArray("apps")?.length() ?: 0) > 0)
            assertEquals(RULE_NEVER, copy.view(Clock.now() + 1).settings.rules["site:example.org"])
        } finally {
            dir.deleteRecursively()
            kids.deleteRecursively()
        }
    }
}
