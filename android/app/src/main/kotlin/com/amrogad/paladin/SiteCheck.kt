package com.amrogad.paladin

import java.net.IDN
import java.net.URLDecoder
import java.text.Normalizer
import java.util.Arrays
import java.util.Locale

/**
 * Whether a browser's address bar shows something to block: a site on the built-in adult list or in the person's
 * own site rules (its subdomains too), or a blocked word in the address or the search terms. Each address is
 * checked and forgotten; nothing is kept.
 */
class SiteCheck(sites: Sequence<String> = emptySequence()) {
    /** The built-in list as sorted 64-bit hashes: under 1 MB for 100,000 sites, where strings would take about 10. */
    private val hashes: LongArray = run {
        var a = LongArray(1024)
        var n = 0
        for (line in sites) {
            val s = line.trim()
            if (s.isEmpty() || s.startsWith('#')) continue
            if (n == a.size) a = a.copyOf(n * 2)
            a[n++] = hash(s)
        }
        a.copyOf(n).also { it.sort() }
    }

    val size get() = hashes.size

    /** [filter] adds the built-in adult sites and words to the person's own [ruleSites] and [ruleWords]. */
    fun blocks(address: String, filter: Boolean, ruleSites: Set<String>, ruleWords: Set<String>): Boolean {
        host(address)?.let { if (listed(it, filter, ruleSites) || (filter && redditSetting(it, address))) return true }
        if (!filter && ruleWords.isEmpty()) return false
        val words = words(address)
        if (filter && PHRASES.any { phrase -> phrase.all { it in words } }) return true
        return ruleWords.any { normal(it) in words }
    }

    private fun listed(host: String, filter: Boolean, ruleSites: Set<String>): Boolean {
        var h = host
        while (true) {
            if (h in ruleSites || (filter && Arrays.binarySearch(hashes, hash(h)) >= 0)) return true
            val dot = h.indexOf('.')
            if (dot < 0) return false
            h = h.substring(dot + 1)
        }
    }

    companion object {
        /** "The", "and the", "with the" and the like, written onto the front of Arabic words. */
        private val ARABIC_PREFIXES = listOf("وال", "بال", "فال", "كال", "لل", "ال", "و")
        private val MARKS = Regex("[\\p{Mn}\\u0640]")
        private val NOT_WORD = Regex("[^\\p{L}\\p{N}]+")

        /** Built-in words, matched whole. Two words count only together, so "sex video" is blocked and "sex
         *  education" isn't. */
        private val PHRASES: List<List<String>> = listOf(
            "porn", "porno", "porns", "pornography", "pornographic", "p0rn", "pr0n", "xxx", "hentai", "nsfw", "nudes",
            "milf", "rule34", "pornhub", "xvideos", "xnxx", "xhamster", "redtube", "youporn", "brazzers", "onlyfans",
            "chaturbate", "stripchat", "camgirl", "camgirls", "blowjob", "handjob", "creampie", "gangbang", "bukkake", "bdsm",
            "sex video", "sex videos", "sex movie", "sex movies", "sex tape", "sex cam", "sex chat", "free sex",
            "nude pics", "nude photos",
            "سكس", "سكسي", "بورن", "بورنو", "اباحي", "اباحيه",
        ).map { normal(it).split(' ') }

        /** Old Reddit, which has no NSFW hiding, and Reddit's settings, where it's switched off. */
        private val OLD_REDDIT = setOf("old.reddit.com", "np.reddit.com", "i.reddit.com")
        private val REDDIT_SETTINGS = listOf("settings", "prefs", "over18")

        private fun redditSetting(host: String, address: String): Boolean {
            if (host in OLD_REDDIT) return true
            if (host != "reddit.com" && !host.endsWith(".reddit.com")) return false
            val path = address.trim().substringAfter("://").substringAfter('/', "").lowercase(Locale.ROOT)
            return REDDIT_SETTINGS.any { path == it || path.startsWith("$it/") || path.startsWith("$it?") }
        }

        /** FNV-1a. */
        private fun hash(s: String): Long {
            var h = -0x340d631b7bdddcdbL
            for (ch in s) h = (h xor ch.code.toLong()) * 0x100000001b3L
            return h
        }

        /** The site in an address bar's text, or null when it holds search words. */
        internal fun host(address: String): String? {
            val t = address.trim()
            if (t.isEmpty() || t.any { it.isWhitespace() }) return null
            val scheme = t.indexOf("://")
            val slash = t.indexOf('/')
            var h = if (scheme >= 0 && (slash < 0 || scheme < slash)) t.substring(scheme + 3) else t
            h = h.substringBefore('/').substringBefore('?').substringBefore('#').substringAfterLast('@').substringBefore(':').trimEnd('.')
            if ('.' !in h) return null
            return try {
                IDN.toASCII(h, IDN.ALLOW_UNASSIGNED)
            } catch (e: IllegalArgumentException) {
                h
            }.lowercase(Locale.ROOT)
        }

        /** Lowercase, without accent marks or the Arabic stretching line, and with Arabic letters that have more
         *  than one written form made one. */
        internal fun normal(s: String): String = MARKS.replace(Normalizer.normalize(s, Normalizer.Form.NFKC).lowercase(Locale.ROOT), "")
            .replace('أ', 'ا').replace('إ', 'ا').replace('آ', 'ا').replace('ٱ', 'ا').replace('ى', 'ي').replace('ة', 'ه')

        /** The address and search terms as whole words, decoded from the web address form; Arabic words also
         *  count without "the" or "and" on the front. */
        internal fun words(address: String): Set<String> {
            val decoded = try {
                URLDecoder.decode(address, "UTF-8")
            } catch (e: IllegalArgumentException) {
                address
            }
            val out = HashSet<String>()
            for (w in normal(decoded).split(NOT_WORD)) {
                if (w.isEmpty()) continue
                out += w
                ARABIC_PREFIXES.firstOrNull { w.startsWith(it) && w.length - it.length >= 3 }?.let { out += w.substring(it.length) }
            }
            return out
        }
    }
}
