package org.matrix.vector.daemon.data

import java.nio.file.Path
import org.matrix.vector.ipc.LoadedModule

data class ProcessScope(val processName: String, val uid: Int)

/** The same APK can run in hosts using different framework class names. */
class CachedModule(private val obfuscated: Boolean) : LoadedModule() {
  private var alternate: LoadedModule? = null

  fun forProcess(obfuscate: Boolean): LoadedModule? {
    if (obfuscate == obfuscated) return this
    // Read the APK again only for the first host needing the other variant. The native
    // obfuscator mutates its input, so each variant needs its own shared memory.
    synchronized(this) {
      alternate?.let { return it }
      val otherCode = FileSystem.loadModule(apkPath, obfuscate).apkOrNull ?: return null
      return LoadedModule().also {
        it.packageName = packageName
        it.apkPath = apkPath
        it.appId = appId
        it.versionCode = versionCode
        it.applicationInfo = applicationInfo
        it.service = service
        it.code = otherCode
        alternate = it
      }
    }
  }
}

/**
 * An immutable snapshot of the Daemon's state. Any updates will generate a new copy of this class
 * and atomically swap the reference.
 */
data class DaemonState(
    val dexObfuscationDisabled: Set<String> = emptySet(),
    // States initialized after system services are ready
    val isCacheReady: Boolean = false,
    val managerUid: Int = -1,
    val miscPath: Path? = null,
    val modules: Map<String, CachedModule> = emptyMap(),
    val scopes: Map<ProcessScope, List<CachedModule>> = emptyMap(),
    /**
     * Modules the user enabled that the framework could not load, and why.
     *
     * The gap between the two notions of "module" this daemon holds — what was asked for, which
     * lives in the database, and what can actually be loaded, which lives here. They can disagree
     * legitimately: an APK whose path cannot be resolved, or whose DEX will not parse, stays
     * configured and never loads. That difference used to be discarded, and the module simply
     * appeared to be off; it is reported now, because it is the one thing a reader in that
     * situation needs to know.
     */
    val unloadable: Map<String, Int> = emptyMap(),
) {
  fun shouldObfuscate(scope: ProcessScope): Boolean =
      scopes[scope].orEmpty().none { it.packageName in dexObfuscationDisabled }
}
