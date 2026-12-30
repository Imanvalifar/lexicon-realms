package com.lexiconrealms.lexicon_realms

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.PowerManager
import android.provider.Settings
import android.speech.tts.TextToSpeech
import io.flutter.plugin.common.MethodChannel
import com.lexiconrealms.lexicon_realms.billing.CafeBazaarBillingPlugin
import com.ryanheise.audioservice.AudioServiceFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : AudioServiceFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(CafeBazaarBillingPlugin())
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lexicon_realms/reading")
            .setMethodCallHandler { call, result ->
                if (call.method == "canPrefetch") result.success(canPrefetch())
                else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lexicon_realms/speech_setup")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "storage" -> result.success(noBackupFilesDir.absolutePath)
                    "availableBytes" -> result.success(noBackupFilesDir.usableSpace)
                    "settings", "install" -> result.success(openVoiceSetup(call.method == "install"))
                    else -> result.notImplemented()
                }
            }
    }

    private fun canPrefetch(): Boolean {
        val network = getSystemService(ConnectivityManager::class.java) ?: return false
        val power = getSystemService(PowerManager::class.java) ?: return false
        val active = network.getNetworkCapabilities(network.activeNetwork) ?: return false
        return !power.isPowerSaveMode && !network.isActiveNetworkMetered &&
            network.restrictBackgroundStatus == ConnectivityManager.RESTRICT_BACKGROUND_STATUS_DISABLED &&
            active.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) &&
            active.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED)
    }

    // Only the current engine may handle the installer. No package name, URL,
    // reading text or other extras are accepted from the Flutter caller.
    private fun openVoiceSetup(install: Boolean): Boolean {
        if (install) {
            val engine = try {
                Settings.Secure.getString(contentResolver, Settings.Secure.TTS_DEFAULT_SYNTH)
            } catch (_: SecurityException) {
                null
            }
            if (!engine.isNullOrBlank() &&
                launch(Intent(TextToSpeech.Engine.ACTION_INSTALL_TTS_DATA).setPackage(engine))
            ) return true
        }
        return launch(Intent("com.android.settings.TTS_SETTINGS")) ||
            launch(Intent(Settings.ACTION_SETTINGS))
    }

    private fun launch(intent: Intent): Boolean {
        return try {
            startActivity(intent)
            true
        } catch (_: ActivityNotFoundException) {
            false
        } catch (_: SecurityException) {
            false
        }
    }
}
