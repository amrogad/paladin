package com.amrogad.paladin

import org.junit.Assert.assertEquals
import org.junit.Test

class AppNamesTest {
    @Test
    fun knownAppsGetTheirRealName() {
        assertEquals("Reddit", AppNames.guess("com.reddit.frontpage"))
        assertEquals("Chrome", AppNames.guess("com.android.chrome"))
        assertEquals("X", AppNames.guess("com.twitter.android"))
    }

    @Test
    fun othersAreNamedAfterTheMaker() {
        assertEquals("Spotify", AppNames.guess("com.spotify.music"))
        assertEquals("Youtube", AppNames.guess("com.google.android.youtube"))
        assertEquals("Whatsapp", AppNames.guess("com.whatsapp"))
        assertEquals("Maps", AppNames.guess("com.google.android.apps.maps"))
    }

    @Test
    fun oddNamesNeverCrash() {
        assertEquals("Android", AppNames.guess("com.android"))
        assertEquals("Solo", AppNames.guess("solo"))
        assertEquals("", AppNames.guess(""))
    }
}
