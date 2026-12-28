package org.lichess.mobileV2.engine

import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.content.res.Resources
import android.net.Uri
import android.os.Build
import android.util.Log
import org.xmlpull.v1.XmlPullParser
import org.xmlpull.v1.XmlPullParserException
import java.io.File
import java.io.FileOutputStream
import java.io.IOException

data class OexEngineInfo(
  val id: String,
  val name: String,
  val packageName: String,
  val fileName: String,
  val versionCode: Long,
) {
  fun toMap(): Map<String, Any> = mapOf(
    "id" to id,
    "name" to name,
    "packageName" to packageName,
    "fileName" to fileName,
    "versionCode" to versionCode,
  )
}

data class ResolvedOexExecutable(
  val executablePath: String,
  val workingDirectory: String,
) {
  fun toMap(): Map<String, String> = mapOf(
    "executablePath" to executablePath,
    "workingDirectory" to workingDirectory,
  )
}

/**
 * Discovers installed Open Exchange (OEX) chess engine apps and resolves executable paths.
 *
 * On Android 10+ (API 29+), SELinux W^X enforcement prevents executing binaries copied into
 * writable app storage, so only binaries extracted into the provider app's read-only
 * [ApplicationInfo.nativeLibraryDir] are accepted. On API 26-28, legacy ContentProvider-backed
 * OEX packages are also supported by copying into app-private storage cached by versionCode.
 */
class OexEngineResolver(
  private val context: Context,
  private val supportedAbis: Array<String> = Build.SUPPORTED_ABIS,
) {
  private val pm: PackageManager = context.packageManager

  private data class ParsedCandidate(
    val info: OexEngineInfo,
    val appInfo: ApplicationInfo,
    val authority: String?,
    val abiPriority: Int,
  )

  fun listEngines(): List<OexEngineInfo> {
    val candidates = discoverCandidates()
    cleanupStaleCache(candidates)
    return candidates
      .map { it.info }
      .sortedBy { it.name.lowercase() }
  }

  fun resolveExecutable(packageName: String, fileName: String): ResolvedOexExecutable? {
    val targetId = "$packageName:$fileName"
    val candidate = discoverCandidates().firstOrNull { it.info.id == targetId } ?: return null

    val executable = resolveNativeLibraryBinary(candidate.appInfo, candidate.info.fileName)
      ?: resolveLegacyContentProviderBinary(candidate)
      ?: return null

    val workDir = ensureWorkDir(candidate.info.id) ?: return null
    return ResolvedOexExecutable(
      executablePath = executable.absolutePath,
      workingDirectory = workDir.absolutePath,
    )
  }

  private fun discoverCandidates(): List<ParsedCandidate> {
    val intent = Intent(ENGINE_PROVIDER_ACTION)
    val resolveInfos: List<ResolveInfo> =
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
        pm.queryIntentActivities(
          intent,
          PackageManager.ResolveInfoFlags.of(PackageManager.GET_META_DATA.toLong()),
        )
      } else {
        @Suppress("DEPRECATION")
        pm.queryIntentActivities(intent, PackageManager.GET_META_DATA)
      }

    // Deduplicate by (packageName, engineName), keeping the entry matching the highest-priority ABI.
    val bestByName = LinkedHashMap<Pair<String, String>, ParsedCandidate>()

    for (resolveInfo in resolveInfos) {
      val activityInfo = resolveInfo.activityInfo ?: continue
      val packageName = activityInfo.packageName ?: continue
      val appInfo = activityInfo.applicationInfo ?: continue
      val authority = activityInfo.metaData?.getString(AUTHORITY_META_KEY)?.takeIf { it.isNotBlank() }
      val versionCode = getVersionCode(packageName)

      val resources = try {
        pm.getResourcesForApplication(appInfo)
      } catch (e: PackageManager.NameNotFoundException) {
        Log.w(TAG, "Could not load resources for OEX package $packageName", e)
        continue
      }

      val resId = resources.getIdentifier("enginelist", "xml", packageName)
      if (resId == 0) {
        Log.w(TAG, "OEX package $packageName is missing res/xml/enginelist.xml")
        continue
      }

      val parser = try {
        resources.getXml(resId)
      } catch (e: Resources.NotFoundException) {
        Log.w(TAG, "Could not open enginelist.xml for OEX package $packageName", e)
        continue
      }

      val parsed = try {
        parseEngineListXml(parser, packageName, appInfo, authority, versionCode)
      } finally {
        parser.close()
      }

      for (candidate in parsed) {
        if (!isExecutableAvailable(candidate)) {
          Log.w(
            TAG,
            "Skipping OEX engine ${candidate.info.id}: binary not executable from nativeLibraryDir" +
              if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) " (Android 10+ W^X requires nativeLibraryDir)" else "",
          )
          continue
        }

        val key = candidate.info.packageName to candidate.info.name
        val existing = bestByName[key]
        if (existing == null || candidate.abiPriority < existing.abiPriority) {
          bestByName[key] = candidate
        }
      }
    }

    // Also guarantee unique IDs in case two differently named entries share packageName + fileName.
    val seenIds = HashSet<String>()
    return bestByName.values.filter { seenIds.add(it.info.id) }
  }

  private fun parseEngineListXml(
    parser: XmlPullParser,
    packageName: String,
    appInfo: ApplicationInfo,
    authority: String?,
    versionCode: Long,
  ): List<ParsedCandidate> {
    val results = ArrayList<ParsedCandidate>()
    try {
      var eventType = parser.eventType
      while (eventType != XmlPullParser.END_DOCUMENT) {
        if (eventType == XmlPullParser.START_TAG && parser.name.equals("engine", ignoreCase = true)) {
          val name = parser.getAttributeValue(null, "name")?.trim()
          val fileName = parser.getAttributeValue(null, "filename")?.trim()
          val targetSpec = parser.getAttributeValue(null, "target")?.trim()

          if (!name.isNullOrEmpty() && !fileName.isNullOrEmpty() && !targetSpec.isNullOrEmpty()) {
            val abiPriority = bestAbiPriority(targetSpec)
            if (abiPriority != Int.MAX_VALUE) {
              results.add(
                ParsedCandidate(
                  info = OexEngineInfo(
                    id = "$packageName:$fileName",
                    name = name,
                    packageName = packageName,
                    fileName = fileName,
                    versionCode = versionCode,
                  ),
                  appInfo = appInfo,
                  authority = authority,
                  abiPriority = abiPriority,
                ),
              )
            }
          }
        }
        eventType = parser.next()
      }
    } catch (e: XmlPullParserException) {
      Log.w(TAG, "Malformed enginelist.xml in $packageName", e)
    } catch (e: IOException) {
      Log.w(TAG, "Failed to read enginelist.xml in $packageName", e)
    }
    return results
  }

  private fun bestAbiPriority(targetSpec: String): Int {
    var best = Int.MAX_VALUE
    for (rawTarget in targetSpec.split('|')) {
      val cpuTarget = rawTarget.trim()
      if (cpuTarget.isEmpty()) continue
      val index = supportedAbis.indexOf(cpuTarget)
      if (index in 0 until best) {
        best = index
      }
    }
    return best
  }

  private fun isExecutableAvailable(candidate: ParsedCandidate): Boolean {
    if (resolveNativeLibraryBinary(candidate.appInfo, candidate.info.fileName) != null) {
      return true
    }
    // On API 26-28, legacy ContentProvider extraction into filesDir is still permitted.
    return Build.VERSION.SDK_INT < Build.VERSION_CODES.Q && candidate.authority != null
  }

  /**
   * Resolves the engine binary from the provider's read-only [ApplicationInfo.nativeLibraryDir].
   * Rejects any path traversal outside [ApplicationInfo.nativeLibraryDir].
   */
  private fun resolveNativeLibraryBinary(appInfo: ApplicationInfo, fileName: String): File? {
    val nativeLibDirPath = appInfo.nativeLibraryDir ?: return null
    val nativeLibDir = File(nativeLibDirPath)
    if (!nativeLibDir.isDirectory) return null

    val direct = safeChildFile(nativeLibDir, fileName)
    if (direct != null && direct.isFile && direct.canExecute()) {
      return direct
    }

    // Some packages declare a relative path like "arm64-v8a/libengine.so" while Android extracts
    // the file directly under nativeLibraryDir by its basename.
    val baseName = File(fileName).name
    if (baseName.isNotEmpty() && baseName != fileName) {
      val byBaseName = safeChildFile(nativeLibDir, baseName)
      if (byBaseName != null && byBaseName.isFile && byBaseName.canExecute()) {
        return byBaseName
      }
    }

    return null
  }

  /**
   * Legacy fallback for API < 29: copies the engine from the provider's ContentProvider into
   * app-private storage, cached by provider versionCode.
   */
  private fun resolveLegacyContentProviderBinary(candidate: ParsedCandidate): File? {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) return null
    val authority = candidate.authority ?: return null

    val binDir = File(context.filesDir, OEX_BIN_SUBDIR)
    if (!binDir.exists() && !binDir.mkdirs()) return null

    val baseKey = sanitizeFileComponent(candidate.info.id)
    val targetFile = safeChildFile(binDir, baseKey) ?: return null
    val versionFile = safeChildFile(binDir, "$baseKey.version") ?: return null
    val expectedVersion = candidate.info.versionCode.toString()

    if (targetFile.isFile && targetFile.canExecute() &&
      versionFile.isFile && runCatching { versionFile.readText().trim() }.getOrNull() == expectedVersion
    ) {
      return targetFile
    }

    val uri = Uri.Builder()
      .scheme("content")
      .authority(authority)
      .appendEncodedPath(Uri.encode(candidate.info.fileName, "/"))
      .build()

    val tempFile = safeChildFile(binDir, "$baseKey.tmp") ?: return null
    try {
      val input = context.contentResolver.openInputStream(uri)
        ?: throw IOException("ContentProvider returned null stream for $uri")
      input.use { inStream ->
        FileOutputStream(tempFile).use { outStream ->
          val buffer = ByteArray(COPY_BUFFER_SIZE)
          while (true) {
            val read = inStream.read(buffer)
            if (read == -1) break
            outStream.write(buffer, 0, read)
          }
          outStream.fd.sync()
        }
      }
      if (!tempFile.setExecutable(true, true)) {
        throw IOException("Failed to mark ${tempFile.name} executable")
      }
      if (targetFile.exists()) targetFile.delete()
      if (!tempFile.renameTo(targetFile)) {
        throw IOException("Failed to move ${tempFile.name} into place")
      }
      versionFile.writeText(expectedVersion)
      return targetFile
    } catch (e: Exception) {
      Log.w(TAG, "Failed to extract legacy OEX binary for ${candidate.info.id}", e)
      tempFile.delete()
      return null
    }
  }

  private fun ensureWorkDir(engineId: String): File? {
    val root = File(context.filesDir, OEX_WORK_SUBDIR)
    if (!root.exists() && !root.mkdirs()) return null
    val dir = safeChildFile(root, sanitizeFileComponent(engineId)) ?: return null
    if (!dir.exists() && !dir.mkdirs()) return null
    return dir
  }

  private fun cleanupStaleCache(activeCandidates: List<ParsedCandidate>) {
    val binDir = File(context.filesDir, OEX_BIN_SUBDIR)
    if (!binDir.isDirectory) return
    val activeKeys = activeCandidates.mapTo(HashSet()) { sanitizeFileComponent(it.info.id) }
    binDir.listFiles()?.forEach { file ->
      val key = file.name.removeSuffix(".version").removeSuffix(".tmp")
      if (key !in activeKeys) {
        file.delete()
      }
    }
  }

  private fun getVersionCode(packageName: String): Long {
    val packageInfo: PackageInfo = try {
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
        pm.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(0))
      } else {
        @Suppress("DEPRECATION")
        pm.getPackageInfo(packageName, 0)
      }
    } catch (e: PackageManager.NameNotFoundException) {
      return 0L
    }
    return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
      packageInfo.longVersionCode
    } else {
      @Suppress("DEPRECATION")
      packageInfo.versionCode.toLong()
    }
  }

  private fun safeChildFile(parentDir: File, relativePath: String): File? {
    val canonicalParent = try {
      parentDir.canonicalFile
    } catch (e: IOException) {
      return null
    }
    val candidate = try {
      File(canonicalParent, relativePath).canonicalFile
    } catch (e: IOException) {
      return null
    }
    val parentPrefix = if (canonicalParent.path.endsWith(File.separator)) {
      canonicalParent.path
    } else {
      canonicalParent.path + File.separator
    }
    return if (candidate.path.startsWith(parentPrefix)) candidate else null
  }

  private fun sanitizeFileComponent(value: String): String =
    value.replace(NON_SAFE_CHAR_REGEX, "_")

  companion object {
    private const val TAG = "OexEngineResolver"
    private const val ENGINE_PROVIDER_ACTION = "intent.chess.provider.ENGINE"
    private const val AUTHORITY_META_KEY = "chess.provider.engine.authority"
    private const val OEX_BIN_SUBDIR = "oex/bin"
    private const val OEX_WORK_SUBDIR = "oex/work"
    private const val COPY_BUFFER_SIZE = 64 * 1024
    private val NON_SAFE_CHAR_REGEX = Regex("[^A-Za-z0-9._-]")
  }
}