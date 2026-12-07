package com.amrogad.paladin

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class DnsTest {
    @Test
    fun filterAddressesThatWork() {
        for (host in listOf(Dns.RECOMMENDED, "adult-filter-dns.cleanbrowsing.org", "dns.google", "family.adguard-dns.com", "1dot1dot1dot1.cloudflare-dns.com")) {
            assertTrue(host, Dns.valid(host))
        }
    }

    @Test
    fun notAHostName() {
        for (host in listOf("", "localhost", "1.1.1.1", "dns..google", "-dns.google", "dns-.google", "dns.google.", "https://dns.google", "dns google.com", "DNS.google")) {
            assertFalse(host, Dns.valid(host))
        }
    }
}
