package tech.hammerhead.hopline

import android.net.wifi.WifiManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val multicastLock by lazy {
        applicationContext.getSystemService(WifiManager::class.java)
            .createMulticastLock("hopline:discovery")
            .apply { setReferenceCounted(false) }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        if (!isContextInstalled) {
            NativeContext.install(applicationContext)
            isContextInstalled = true
        }
        multicastLock.acquire()
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hopline/files")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openFile" -> result.success(openFile(call.arguments as String))
                    "openFolder" -> result.success(openFolderOf(call.arguments as String))
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        multicastLock.release()
        super.onDestroy()
    }

    private companion object {
        var isContextInstalled = false
    }
}
