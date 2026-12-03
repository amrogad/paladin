package com.amrogad.paladin

/** A readable name for an app that isn't on the phone, so people never see a package name. */
object AppNames {
    private val KNOWN = mapOf(
        "com.reddit.frontpage" to "Reddit",
        "com.snapchat.android" to "Snapchat",
        "com.twitter.android" to "X",
        "com.instagram.android" to "Instagram",
        "com.facebook.katana" to "Facebook",
        "com.zhiliaoapp.musically" to "TikTok",
        "com.android.chrome" to "Chrome",
        "org.chromium.chrome" to "Chromium",
        "com.mi.globalbrowser" to "Mi Browser",
        "com.android.browser" to "Browser",
        "com.sec.android.app.sbrowser" to "Samsung Internet",
        "com.heytap.browser" to "HeyTap Browser",
        "com.huawei.browser" to "Huawei Browser",
        "com.opera.browser" to "Opera",
        "com.UCMobile.intl" to "UC Browser",
        "com.microsoft.emmx" to "Edge",
        "net.quetta.browser" to "Quetta",
        "org.cygnusx1.continuum" to "Continuum",
        "com.laurencedawson.reddit_sync" to "Sync for Reddit",
        "ml.docilealligator.infinityforreddit" to "Infinity for Reddit",
        "free.reddit.news" to "Relay for Reddit",
        "org.quantumbadger.redreader" to "RedReader",
        "me.ccrama.redditslide" to "Slide for Reddit",
        "com.onelouder.baconreader" to "BaconReader",
        "com.andrewshu.android.reddit" to "reddit is fun",
        "com.rubenmayayo.reddit" to "Boost for Reddit",
    )
    private val FILLER = setOf("android", "google", "apps", "app", "mobile", "client", "www")

    /** com.reddit.frontpage is "Reddit"; an unknown one is named after its maker, like com.spotify.music "Spotify". */
    fun guess(pkg: String): String {
        KNOWN[pkg]?.let { return it }
        val parts = pkg.split('.').filter { it.isNotEmpty() }
        val word = parts.drop(1).firstOrNull { it.lowercase() !in FILLER } ?: parts.lastOrNull() ?: pkg
        return word.replaceFirstChar { it.uppercase() }
    }
}
