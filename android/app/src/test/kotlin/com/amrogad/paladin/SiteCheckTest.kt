package com.amrogad.paladin

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File

class SiteCheckTest {
    private val builtIn = File("src/main/res/raw/adult_sites.txt").useLines { SiteCheck(it) }
    private val small = SiteCheck(sequenceOf("# a comment", "", "adult.example", "x.test"))

    private fun adult(address: String) = builtIn.blocks(address, true, emptySet(), emptySet())

    @Test
    fun theBuiltInListLoads() {
        assertTrue(builtIn.size > 100_000)
        assertEquals(2, small.size)
    }

    @Test
    fun aListedSiteIsBlockedWithItsSubdomains() {
        assertTrue(adult("pornhub.com"))
        assertTrue(adult("https://www.pornhub.com/view_video.php?viewkey=1"))
        assertTrue(adult("M.XVIDEOS.COM/"))
        assertTrue(small.blocks("https://cdn.adult.example:8443/a", true, emptySet(), emptySet()))
    }

    @Test
    fun aSiteThatOnlyLooksLikeOneIsNot() {
        assertFalse(small.blocks("notadult.example", true, emptySet(), emptySet()))
        assertFalse(small.blocks("adult.example.org", true, emptySet(), emptySet()))
        assertFalse(adult("google.com/search?q=weather"))
        assertFalse(adult("en.wikipedia.org/wiki/Sex_education"))
        assertFalse(adult("github.com/x.com"))
    }

    @Test
    fun searchWordsAreBlockedWhole() {
        assertTrue(adult("google.com/search?q=free+porn&oq=free"))
        assertTrue(adult("free porn"))
        assertTrue(adult("duckduckgo.com/?q=hentai%20art"))
        assertTrue(adult("Sex Tape"))
        assertTrue(adult("ＰＯＲＮ"))
        assertFalse(adult("sex education"))
        assertFalse(adult("t-shirt size xxxl"))
        assertFalse(adult("water milfoil"))
    }

    @Test
    fun arabicSearchesAreBlockedInTheirUsualSpellings() {
        assertTrue(adult("افلام سكس"))
        assertTrue(adult("السكس"))
        assertTrue(adult("سكسى"))
        assertTrue(adult("الإباحية"))
        assertTrue(adult("google.com/search?q=%D8%B3%D9%83%D8%B3"))
        assertTrue(adult("سـكـس"))
        // A goatee: it starts with the same letters but is another word.
        assertFalse(adult("سكسوكة"))
    }

    @Test
    fun withTheFilterOffOnlyThePersonsOwnRulesCount() {
        assertFalse(builtIn.blocks("pornhub.com", false, emptySet(), emptySet()))
        assertFalse(builtIn.blocks("free porn", false, emptySet(), emptySet()))
        assertTrue(builtIn.blocks("https://news.example.com/x", false, setOf("example.com"), emptySet()))
        assertTrue(builtIn.blocks("casino gambling tips", false, emptySet(), setOf("gambling")))
        assertTrue(builtIn.blocks("google.com/search?q=Gambling", false, emptySet(), setOf("gambling")))
        assertFalse(builtIn.blocks("gamblingaddiction.org", false, emptySet(), setOf("gambling")))
    }

    @Test
    fun redditsAdultSettingsAndOldSiteAreBlockedWithTheFilterOn() {
        assertTrue(adult("reddit.com/settings/preferences"))
        assertTrue(adult("https://www.reddit.com/prefs"))
        assertTrue(adult("old.reddit.com/r/pics"))
        assertTrue(adult("www.reddit.com/over18?dest=x"))
        assertFalse(adult("reddit.com/r/settingsfans"))
        assertFalse(adult("reddit.com/r/flutterdev"))
        assertFalse(builtIn.blocks("reddit.com/settings", false, emptySet(), emptySet()))
    }

    @Test
    fun theSiteIsReadFromWhatTheAddressBarShows() {
        assertEquals("x.com", SiteCheck.host("view-source:https://x.com/a"))
        assertEquals("x.com", SiteCheck.host("x.com/p?u=http://y.com"))
        assertEquals("x.com", SiteCheck.host("user:pw@X.com:8080/"))
        assertEquals("xn--e1afmkfd.xn--p1ai", SiteCheck.host("пример.рф"))
        assertNull(SiteCheck.host("about:blank"))
        assertNull(SiteCheck.host("chrome://newtab"))
        assertNull(SiteCheck.host("free porn"))
        assertNull(SiteCheck.host(""))
    }
}
