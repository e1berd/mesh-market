package tech.hammerhead.hopline

import android.content.Context

object NativeContext {
    init {
        System.loadLibrary("hopline_ffi")
    }

    external fun install(context: Context)
}
