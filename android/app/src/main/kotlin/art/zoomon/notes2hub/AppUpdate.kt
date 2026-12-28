// From jejezz/application-release-templates common/android @ conventions-v1.
package art.zoomon.notes2hub

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/** 플러그인의 FileProvider와 매니페스트에서 이름이 겹치지 않게 따로 둔다. */
class AppUpdateFileProvider : FileProvider()

/**
 * 받은 새 버전 APK를 시스템 설치 화면에 넘긴다 (Dart `lib/update/android_update.dart`).
 * "이 출처의 앱 설치"를 허용하지 않았으면 그 설정 화면을 열고 "needsPermission"을 돌려준다.
 * 결과: "started" · "needsPermission" · "failed".
 */
object AppUpdate {
    private const val APK = "application/vnd.android.package-archive"

    fun register(app: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, "app_update").setMethodCallHandler { call, result ->
            if (call.method != "install") return@setMethodCallHandler result.notImplemented()
            val path = call.argument<String>("path")
            if (path == null) result.error("args", "path is required", null) else result.success(install(app, path))
        }
    }

    private fun install(app: Context, path: String): String {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !app.packageManager.canRequestPackageInstalls()) {
                app.startActivity(
                    Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:${app.packageName}"))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
                return "needsPermission"
            }
            // 파일이 app_updates/ 밖에 있으면 IllegalArgumentException.
            val uri = FileProvider.getUriForFile(app, "${app.packageName}.appupdate", File(path))
            app.startActivity(
                Intent(Intent.ACTION_VIEW)
                    .setDataAndType(uri, APK)
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK),
            )
            return "started"
        } catch (e: ActivityNotFoundException) {
            return "failed"
        } catch (e: IllegalArgumentException) {
            return "failed"
        }
    }
}
