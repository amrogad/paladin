package com.amrogad.paladin.core

import org.json.JSONArray
import org.json.JSONObject

/** Reading the stored files strictly: a field of the wrong kind makes the whole record unreadable, as it
 *  always did on the PC, instead of quietly turning into a zero. */
class BadData(message: String) : Exception(message)

internal fun JSONObject.long(key: String): Long = when (val v = opt(key)) {
    is Int -> v.toLong()
    is Long -> v
    null -> throw BadData("missing field `$key`")
    else -> throw BadData("`$key` isn't a whole number")
}

internal fun JSONObject.longOr(key: String, default: Long): Long = if (has(key)) long(key) else default

internal fun JSONObject.unsigned(key: String, max: Long = Long.MAX_VALUE): Long {
    val v = long(key)
    if (v < 0 || v > max) throw BadData("`$key` is out of range")
    return v
}

internal fun JSONObject.text(key: String): String = when (val v = opt(key)) {
    is String -> v
    null -> throw BadData("missing field `$key`")
    else -> throw BadData("`$key` isn't text")
}

internal fun JSONObject.flag(key: String): Boolean = when (val v = opt(key)) {
    is Boolean -> v
    null -> throw BadData("missing field `$key`")
    else -> throw BadData("`$key` isn't true or false")
}

/** An optional field: absent or null is null. */
internal fun JSONObject.textOrNull(key: String): String? =
    if (!has(key) || isNull(key)) null else text(key)

internal fun JSONObject.longOrNull(key: String): Long? =
    if (!has(key) || isNull(key)) null else long(key)

internal fun JSONObject.obj(key: String): JSONObject = opt(key) as? JSONObject ?: throw BadData("`$key` isn't an object")

internal fun JSONObject.array(key: String): JSONArray = opt(key) as? JSONArray ?: throw BadData("`$key` isn't a list")

internal const val BOM = '\uFEFF'

/** Parses one JSON value and nothing after it, with a leading byte-order mark allowed. */
internal fun parseValue(text: String): Any? {
    val t = org.json.JSONTokener(text.trimStart(BOM))
    val v = try {
        t.nextValue()
    } catch (e: StackOverflowError) {
        // org.json has no nesting limit, so a stranger's message of thousands of brackets would otherwise
        // overflow the stack and take the app, and the guard with it, down.
        throw BadData("nested too deep")
    }
    if (t.nextClean() != 0.toChar()) throw BadData("trailing characters")
    return v
}

/** Parses one JSON object and nothing after it, with a leading byte-order mark allowed. */
internal fun parseObject(text: String): JSONObject = parseValue(text) as? JSONObject ?: throw BadData("not a JSON object")
