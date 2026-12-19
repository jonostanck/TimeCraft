package com.timecraft.probe

import com.google.gson.Strictness
import com.google.gson.stream.JsonReader
import com.google.gson.stream.JsonToken
import java.io.StringReader

/** Reject duplicate field names before the tree parser can discard earlier values. */
object StrictJson {
    fun uniqueFields(text: String): Boolean = runCatching {
        JsonReader(StringReader(text)).use { reader ->
            reader.setStrictness(Strictness.STRICT)
            fun value(depth: Int) {
                require(depth <= 64)
                when (reader.peek()) {
                    JsonToken.BEGIN_OBJECT -> {
                        reader.beginObject()
                        val names = mutableSetOf<String>()
                        while (reader.hasNext()) { require(names.add(reader.nextName())); value(depth + 1) }
                        reader.endObject()
                    }
                    JsonToken.BEGIN_ARRAY -> {
                        reader.beginArray()
                        while (reader.hasNext()) value(depth + 1)
                        reader.endArray()
                    }
                    JsonToken.STRING, JsonToken.NUMBER -> reader.nextString()
                    JsonToken.BOOLEAN -> reader.nextBoolean()
                    JsonToken.NULL -> reader.nextNull()
                    else -> error("Invalid JSON")
                }
            }
            value(0)
            reader.peek() == JsonToken.END_DOCUMENT
        }
    }.getOrDefault(false)
}
