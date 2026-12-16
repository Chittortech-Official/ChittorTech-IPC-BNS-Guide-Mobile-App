package com.chittortech.police_legal_assistant

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.chittortech.police_legal_assistant/external"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> {
                        val url = call.argument<String>("url")
                        if (url.isNullOrBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                            startActivity(intent)
                            result.success(true)
                        } catch (_: ActivityNotFoundException) {
                            result.success(false)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }

                    "openEmail" -> {
                        val to = (call.argument<String>("to") ?: "").trim()
                        val subject = call.argument<String>("subject") ?: ""
                        val body = call.argument<String>("body") ?: ""
                        try {
                            val mailtoUri = Uri.parse(
                                "mailto:$to?subject=${Uri.encode(subject)}&body=${Uri.encode(body)}"
                            )
                            val intent = Intent(Intent.ACTION_SENDTO).apply {
                                data = mailtoUri
                                putExtra(Intent.EXTRA_EMAIL, arrayOf(to))
                                putExtra(Intent.EXTRA_SUBJECT, subject)
                                putExtra(Intent.EXTRA_TEXT, body)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: ActivityNotFoundException) {
                            result.success(false)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }

                    "appVersion" -> {
                        try {
                            val info = packageManager.getPackageInfo(packageName, 0)
                            result.success(info.versionName ?: "1.0.0")
                        } catch (_: Exception) {
                            result.success("1.0.0")
                        }
                    }

                    "androidRelease" -> {
                        result.success(Build.VERSION.RELEASE)
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
