package com.craftlineinteractive.webpocket

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "web_pocket/share_in"
        private const val MAX_TEXT_LENGTH = 20000
        private const val METHOD_GET_INITIAL = "getInitialShare"
        private const val METHOD_RECEIVED = "shareReceived"
        private const val METHOD_FINISH = "finishShare"
    }

    private var channel: MethodChannel? = null
    private var pendingShare: Map<String, String>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // A share that launched the activity is read once on first create.
        // A recreated activity (savedInstanceState != null) must not re-deliver.
        if (savedInstanceState == null) {
            pendingShare = extractShare(intent)
        }
        super.onCreate(savedInstanceState)
        consumeShareIntent()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).also { methodChannel ->
            methodChannel.setMethodCallHandler { call, result ->
                when (call.method) {
                    METHOD_GET_INITIAL -> {
                        val share = pendingShare
                        pendingShare = null
                        result.success(share)
                    }
                    METHOD_FINISH -> {
                        result.success(null)
                        moveTaskToBack(true)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val share = extractShare(intent)
        consumeShareIntent()
        if (share == null) return
        pendingShare = share
        channel?.invokeMethod(METHOD_RECEIVED, share)
    }

    // Reads ACTION_SEND + text/plain only. Empty text and other actions or
    // MIME types are ignored (images and ACTION_SEND_MULTIPLE are unsupported).
    private fun extractShare(intent: Intent?): Map<String, String>? {
        if (intent == null || intent.action != Intent.ACTION_SEND) return null
        val type = intent.type ?: return null
        if (!type.startsWith("text/plain")) return null
        val raw = intent.getStringExtra(Intent.EXTRA_TEXT) ?: return null
        val text = raw.trim()
        if (text.isEmpty()) return null
        val capped = if (text.length > MAX_TEXT_LENGTH) {
            text.substring(0, MAX_TEXT_LENGTH)
        } else {
            text
        }
        val result = HashMap<String, String>()
        result["text"] = capped
        val subject = intent.getStringExtra(Intent.EXTRA_SUBJECT)?.trim()
        if (!subject.isNullOrEmpty()) result["subject"] = subject
        return result
    }

    // Clears the share payload and action after reading, so rotation,
    // activity recreation or resume never delivers the same intent again.
    private fun consumeShareIntent() {
        val current = intent ?: return
        if (current.action == Intent.ACTION_SEND ||
            current.action == Intent.ACTION_SEND_MULTIPLE
        ) {
            current.removeExtra(Intent.EXTRA_TEXT)
            current.removeExtra(Intent.EXTRA_SUBJECT)
            current.removeExtra(Intent.EXTRA_TITLE)
            current.removeExtra(Intent.EXTRA_STREAM)
            current.type = null
            current.action = Intent.ACTION_MAIN
            setIntent(current)
        }
    }
}
