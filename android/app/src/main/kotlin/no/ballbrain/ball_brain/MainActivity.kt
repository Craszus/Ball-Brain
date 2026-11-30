package no.ballbrain.ball_brain

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/** Egen underklasse, så den ikke kolliderer med FileProvider fra andre biblioteker. */
class UpdateFileProvider : FileProvider()

/**
 * Oppdatering inne i appen (lib/services/apk_installer.dart): appen henter APK-en til sitt eget
 * mellomlager og ber Android installere den. Android spør alltid brukeren, og godtar bare en
 * fil signert med samme nøkkel som appen. Må fjernes før appen legges i Google Play.
 */
class MainActivity : FlutterActivity() {
    private fun updateDir() = File(cacheDir, "updates").apply { mkdirs() }

    private fun canInstall() =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O || packageManager.canRequestPackageInstalls()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ball_brain/update")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "dir" -> result.success(updateDir().absolutePath)
                        "canInstall" -> result.success(canInstall())
                        "openSettings" -> {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                startActivity(
                                    Intent(
                                        Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                        Uri.parse("package:$packageName")
                                    )
                                )
                            }
                            result.success(null)
                        }
                        "install" -> {
                            val file = File(call.argument<String>("path")!!)
                            // bare filer fra vårt eget mellomlager
                            require(file.canonicalFile.parentFile == updateDir().canonicalFile)
                            val uri = FileProvider.getUriForFile(this, "$packageName.updates", file)
                            startActivity(
                                Intent(Intent.ACTION_VIEW)
                                    .setDataAndType(uri, "application/vnd.android.package-archive")
                                    .addFlags(
                                        Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                            Intent.FLAG_ACTIVITY_NEW_TASK
                                    )
                            )
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("update", e.message, null)
                }
            }
    }
}
