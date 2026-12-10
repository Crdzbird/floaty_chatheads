package ni.devotion.floaty_chatheads.services

/** Identifies an overlay engine by the Dart entry point it runs. */
internal object EngineKeys {
    /** Key of the engine running [entryPoint] from [library], or the root library when null. */
    fun of(entryPoint: String, library: String?): String = "${library.orEmpty()}#$entryPoint"
}
