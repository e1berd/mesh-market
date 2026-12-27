package tech.hammerhead.hopline

import android.net.wifi.WifiManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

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

    override fun onDestroy() {
        multicastLock.release()
        super.onDestroy()
    }

    private companion object {
        var isContextInstalled = false
    }
}
