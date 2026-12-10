package ni.devotion.floaty_chatheads.services

import android.content.Context
import android.content.SharedPreferences
import ni.devotion.floaty_chatheads.session.OverlaySettings
import ni.devotion.floaty_chatheads.utils.Constants
import org.json.JSONObject

/**
 * Saves the shown overlay to SharedPreferences, as one JSON object made
 * by [SettingsCodec], so it can be restored after app death (START_STICKY
 * restart). Values saved field by field by 3.2.0 are still read when no
 * JSON object was saved yet.
 */
internal class ConfigPersistence(private val context: Context) {

    private fun prefs(): SharedPreferences =
        context.getSharedPreferences(Constants.PREFS_NAME, Context.MODE_PRIVATE)

    /** Saves [entryPoint] and [settings]. */
    fun persist(entryPoint: String, settings: OverlaySettings) {
        val json = JSONObject()
        SettingsCodec.encode(SavedOverlay(entryPoint, settings)).forEach { (key, value) ->
            when (value) {
                null -> Unit
                is Map<*, *> -> json.put(key, JSONObject(value))
                else -> json.put(key, value)
            }
        }
        prefs().edit().putString(Constants.PREF_OVERLAY_SETTINGS, json.toString()).apply()
    }

    /** The saved overlay, its unsaved values taken from [current], or null when none was saved. */
    fun restore(current: OverlaySettings): SavedOverlay? {
        val prefs = prefs()
        val saved = readJson(prefs)?.let { SettingsCodec.decode(it, current) }
        if (saved != null) return saved
        return LegacySettingsReader.read(prefs.all, current, ::parsePalette)
    }

    /** Clears all persisted config. */
    fun clear() {
        prefs().edit().clear().apply()
    }

    /** Reads just the entry point without restoring the full config. */
    fun readEntryPoint(): String? {
        val prefs = prefs()
        val saved = readJson(prefs)?.get("entryPoint") as? String
        return saved ?: prefs.getString(Constants.PREF_ENTRY_POINT, null)
    }

    private fun readJson(prefs: SharedPreferences): Map<String, Any?>? {
        val text = prefs.getString(Constants.PREF_OVERLAY_SETTINGS, null) ?: return null
        return try {
            toMap(JSONObject(text))
        } catch (_: Exception) {
            null
        }
    }

    private fun toMap(json: JSONObject): Map<String, Any?> =
        json.keys().asSequence().associateWith { key ->
            when (val value = json.get(key)) {
                is JSONObject -> toMap(value)
                JSONObject.NULL -> null
                else -> value
            }
        }

    private fun parsePalette(text: String): Map<String, Int>? = try {
        val json = JSONObject(text)
        json.keys().asSequence().associateWith { json.getInt(it) }
    } catch (_: Exception) {
        null
    }
}
