package com.amrogad.paladin

import com.amrogad.paladin.DnsCheck.Answer
import com.amrogad.paladin.DnsCheck.Verdict
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assume.assumeTrue
import org.junit.Test

class DnsCheckTest {
    private val names = listOf("pornhub.com", "xvideos.com", "xnxx.com", "redtube.com", "youporn.com")
    private val real = mapOf(
        "pornhub.com" to Answer(0, setOf("66.254.114.41")),
        "xvideos.com" to Answer(0, setOf("185.88.181.2", "185.88.181.3")),
        "xnxx.com" to Answer(0, setOf("185.88.181.59")),
        "redtube.com" to Answer(0, setOf("66.254.114.79")),
        "youporn.com" to Answer(0, setOf("66.254.114.62")),
    )

    @Test
    fun aDnsThatGivesTheRealAddressesDoesNotBlock() {
        assertEquals(Verdict.OPEN, DnsCheck.verdict(real, real))
    }

    @Test
    fun nothingZerosOrABlockPageCountAsBlocking() {
        val filter = mapOf(
            "pornhub.com" to Answer(3, emptySet()),
            "xvideos.com" to Answer(0, setOf("0.0.0.0")),
            "xnxx.com" to Answer(0, setOf("127.0.0.1")),
            "redtube.com" to Answer(0, setOf("185.228.168.10")),
            "youporn.com" to Answer(0, emptySet()),
        )
        assertEquals(Verdict.BLOCKS, DnsCheck.verdict(filter, real))
    }

    @Test
    fun oneMissedSiteIsPutDownToTheFilter() {
        val filter = names.associateWith { Answer(3, emptySet()) } + ("xnxx.com" to real["xnxx.com"])
        assertEquals(Verdict.BLOCKS, DnsCheck.verdict(filter, real))
    }

    @Test
    fun twoRealAnswersMeanItDoesNotBlock() {
        val filter = names.associateWith { Answer(3, emptySet()) } + ("xnxx.com" to real["xnxx.com"]) + ("pornhub.com" to real["pornhub.com"])
        assertEquals(Verdict.OPEN, DnsCheck.verdict(filter, real))
    }

    @Test
    fun aDnsThatDoesNotAnswerCannotBeChecked() {
        assertEquals(Verdict.UNREACHABLE, DnsCheck.verdict(names.associateWith { null }, real))
    }

    @Test
    fun realLookingAnswersWithNothingToCompareCannotBeChecked() {
        assertEquals(Verdict.UNREACHABLE, DnsCheck.verdict(real, names.associateWith { null }))
    }

    @Test
    fun blockedAddresses() {
        for (ip in listOf("0.0.0.0", "127.0.0.1", "10.1.2.3", "192.168.1.1", "172.16.0.1", "172.31.255.1", "169.254.1.1", "100.64.0.1", "x.y")) {
            assertTrue(ip, DnsCheck.blockedAddress(ip))
        }
        for (ip in listOf("66.254.114.41", "172.32.0.1", "185.228.168.10", "8.8.8.8")) {
            assertFalse(ip, DnsCheck.blockedAddress(ip))
        }
    }

    @Test
    fun aReplyIsReadBackFromTheWire() {
        val q = DnsCheck.query(0x1234, "pornhub.com")
        // The reply: the question echoed, then one A record pointing back at the name (a compressed name).
        val reply = q.copyOf().also {
            it[2] = 0x81.toByte()
            it[3] = 0x80.toByte()
            it[7] = 1
        } + byteArrayOf(0xc0.toByte(), 12, 0, 1, 0, 1, 0, 0, 0, 60, 0, 4, 66, 254.toByte(), 114, 41)
        assertEquals(Answer(0, setOf("66.254.114.41")), DnsCheck.parse(reply, 0x1234))
        assertNull(DnsCheck.parse(reply, 0x4321))
        assertNull(DnsCheck.parse(reply.copyOf(reply.size - 3), 0x1234))
    }

    /** Real servers, only when asked for: PALADIN_NET_TESTS=1. */
    @Test
    fun realServers() {
        assumeTrue(System.getenv("PALADIN_NET_TESTS") == "1")
        assertEquals(Verdict.BLOCKS, DnsCheck.check(Dns.RECOMMENDED))
        assertEquals(Verdict.BLOCKS, DnsCheck.check("family.cloudflare-dns.com"))
        assertEquals(Verdict.OPEN, DnsCheck.check("dns.google"))
        assertEquals(Verdict.OPEN, DnsCheck.check("dns.quad9.net"))
        assertEquals(Verdict.UNREACHABLE, DnsCheck.check("nothing-here.invalid"))
    }
}
