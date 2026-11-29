package com.amrogad.paladin.core

import org.junit.Assert.assertTrue
import org.junit.Assume.assumeTrue
import org.junit.Test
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
}
