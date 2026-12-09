package com.amrogad.paladin

import com.amrogad.paladin.core.Key
import com.amrogad.paladin.core.Target
import org.junit.Assert.assertEquals
import org.junit.Test

/** A change that applied by itself is told by name, read from the shared rules' own words for it. */
class DoneTest {
    @Test
    fun readsEveryLooserChangeTheSharedRulesWrite() {
        assertEquals("rule_gone" to "app:Anavodafone", readDone(Target.Rule("app:anavodafone").describe(0)))
        assertEquals("rule_gone" to "site:example.com", readDone(Target.Rule("site:example.com").describe(0)))
        assertEquals("rule_shorter" to "app:Com.snapchat.android", readDone(Target.Rule("app:com.snapchat.android").describe(24)))
        assertEquals("rule_pause" to "app:Reddit", readDone(Target.Keep("app:reddit").describe(0)))
        assertEquals("unprotected" to "net.quetta.browser", readDone(Target.Protect("net.quetta.browser").describe(0)))
        assertEquals("allowed" to "com.tailscale.ipn", readDone(Target.Allow("com.tailscale.ipn").describe(1)))
        assertEquals("filter_off" to null, readDone(Target.Of(Key.SiteFilter).describe(0)))
        assertEquals("installs_off" to null, readDone(Target.Of(Key.BlockInstalls).describe(0)))
        assertEquals("lock_shorter" to null, readDone(Target.Of(Key.DelayMinutes).describe(120)))
        assertEquals("lock_shorter" to null, readDone(Target.Of(Key.DelayMinutes).describe(0)))
    }

    @Test
    fun anythingElseIsToldAsItIs() {
        assertEquals("other" to null, readDone("5 passes a week"))
        assertEquals("unknown" to null, readDone(""))
    }
}
