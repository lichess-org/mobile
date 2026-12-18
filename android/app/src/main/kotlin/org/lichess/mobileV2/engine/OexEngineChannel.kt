package org.lichess.mobileV2.engine

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Flutter [MethodChannel] bridge for discovering and resolving Android OEX chess engines.
 *
 * PackageManager queries and XML parsing run on a dedicated background thread; replies are posted
 * back on the main looper as required by Flutter's [MethodChannel.Result].
 */
class OexEngineChannel(
  context: Context,
  messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

  private val resolver = OexEngineResolver(context.applicationContext)
  private val channel = MethodChannel(messenger, CHANNEL_NAME)
  private val executor: ExecutorService = Executors.newSingleThreadExecutor()
  private val mainHandler = Handler(Looper.getMainLooper())

  init {
    channel.setMethodCallHandler(this)
  }

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "listEngines" -> {
        executor.execute {
          try {
            val engines = resolver.listEngines().map { it.toMap() }
            mainHandler.post { result.success(engines) }
          } catch (e: Exception) {
            mainHandler.post { result.error("OEX_LIST_ERROR", e.message, null) }
          }
        }
      }

      "resolveExecutable" -> {
        val packageName = call.argument<String>("packageName")
        val fileName = call.argument<String>("fileName")
        if (packageName.isNullOrBlank() || fileName.isNullOrBlank()) {
          result.error("OEX_INVALID_ARGS", "packageName and fileName are required", null)
          return
        }
        executor.execute {
          try {
            val resolved = resolver.resolveExecutable(packageName, fileName)?.toMap()
            mainHandler.post { result.success(resolved) }
          } catch (e: Exception) {
            mainHandler.post { result.error("OEX_RESOLVE_ERROR", e.message, null) }
          }
        }
      }

      else -> result.notImplemented()
    }
  }

  fun dispose() {
    channel.setMethodCallHandler(null)
    executor.shutdownNow()
  }

  companion object {
    const val CHANNEL_NAME = "mobile.lichess.org/oex_engines"
  }
}