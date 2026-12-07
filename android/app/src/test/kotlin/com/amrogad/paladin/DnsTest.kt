package com.amrogad.paladin

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class DnsTest {
    @Test
    fun filterAddressesThatWork() {
        for (host in Dns.SAFE + listOf("dns.google", "1dot1dot1dot1.cloudflare-dns.com")) {
            assertTrue(host, Dns.valid(host))
        }
    }

    @Test
    fun theRecommendedFilterLeadsTheSafeOnes() {
        assertTrue(Dns.SAFE.first() == Dns.RECOMMENDED)
        assertTrue(Dns.SAFE.distinct().size == Dns.SAFE.size)
    }

    @Test
    fun notAHostName() {
        for (host in listOf("", "localhost", "1.1.1.1", "dns..google", "-dns.google", "dns-.google", "dns.google.", "https://dns.google", "dns google.com", "DNS.google")) {
            assertFalse(host, Dns.valid(host))
        }
    }
}
