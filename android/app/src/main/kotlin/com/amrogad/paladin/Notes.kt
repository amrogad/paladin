package com.amrogad.paladin

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import org.json.JSONArray
import org.json.JSONObject
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Locked notes: texts sealed away, each readable only after its own wait. The core keeps the times; the text
 * is encrypted here with a key that never leaves the phone's keystore, so the stored file alone reads as
 * nothing. Only the app's own screens reach these: adb's Control commands don't.
 */
object Notes {
    private const val ALIAS = "paladin_notes"

    private fun key(): SecretKey {
        val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (ks.getKey(ALIAS, null) as? SecretKey)?.let { return it }
        val gen = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        gen.init(
            KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
        return gen.generateKey()
    }

    private fun encrypt(text: String): String {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding").apply { init(Cipher.ENCRYPT_MODE, key()) }
        val out = cipher.iv + cipher.doFinal(text.toByteArray(Charsets.UTF_8))
        return Base64.encodeToString(out, Base64.NO_WRAP)
    }

    private fun decrypt(sealed: String): String {
        val bytes = Base64.decode(sealed, Base64.NO_WRAP)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding").apply { init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(128, bytes, 0, 12)) }
        return String(cipher.doFinal(bytes, 12, bytes.size - 12), Charsets.UTF_8)
    }

    private fun failed(reply: String) = reply.startsWith("That didn't work") || reply.startsWith("Paladin's")

    /** The notes without their text, newest last. Empty when the core can't answer. */
    fun list(c: Context): JSONArray {
        val reply = Core.run(c, "notes")
        return if (failed(reply)) JSONArray() else try {
            JSONArray(reply)
        } catch (e: org.json.JSONException) {
            JSONArray()
        }
    }

    fun seal(c: Context, title: String, text: String, hours: Int): String {
        if (text.isBlank()) return "A note needs some text."
        if (text.length > 4000) return "A note holds 4000 characters at most."
        val arg = JSONObject().put("title", title.trim()).put("sealed", encrypt(text)).put("hours", hours).toString()
        val reply = Core.run(c, "note-seal", arg)
        return if (failed(reply)) reply else "Locked. Reading it waits ${hoursText(hours)} from when you ask."
    }

    fun ask(c: Context, id: Int): String {
        val reply = Core.run(c, "note-ask", id.toString())
        return when {
            failed(reply) -> reply
            reply.contains("open") -> "It's open now."
            else -> "Asked. It opens when the wait is over. You can cancel it in Pending."
        }
    }

    fun close(c: Context, id: Int): String {
        val reply = Core.run(c, "note-close", id.toString())
        return if (failed(reply)) reply else "Locked again."
    }

    fun delete(c: Context, id: Int): String {
        val reply = Core.run(c, "note-delete", id.toString())
        return if (failed(reply)) reply else "Deleted \"$reply\"."
    }

    /** The text, only while the note is open; null otherwise. A key the keystore lost (a phone reset or
     *  restore) can't open it anymore, and says so instead of failing. */
    fun text(c: Context, id: Int): String? {
        val sealed = Core.run(c, "note-text", id.toString())
        if (sealed.isEmpty() || failed(sealed)) return null
        return try {
            decrypt(sealed)
        } catch (e: java.security.GeneralSecurityException) {
            android.util.Log.w(Guard.TAG, "a note couldn't be decrypted", e)
            "This note can't be read on this phone anymore: the key that locked it is gone. Use your paper copy, then delete this note."
        }
    }

    fun any(c: Context) = list(c).length() > 0

    /** Notes waiting to open, for the Pending tab. */
    fun waiting(c: Context): List<Map<String, Any>> {
        val all = list(c)
        return (0 until all.length()).map { all.getJSONObject(it) }.filter { it.optString("state") == "waiting" }.map {
            mapOf(
                "id" to "note:${it.getInt("id")}",
                "what" to "Read the note \"${it.optString("title")}\"",
                "ready" to it.getLong("until") * 1000,
                "created" to it.optLong("asked") * 1000,
                "auto" to true,
            )
        }
    }

    private fun hoursText(h: Int) = when {
        h % 24 == 0 && h == 24 -> "1 day"
        h % 24 == 0 -> "${h / 24} days"
        h == 1 -> "1 hour"
        else -> "$h hours"
    }
}
