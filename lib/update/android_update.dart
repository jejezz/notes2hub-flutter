// From jejezz/application-release-templates common/android @ conventions-v1.
//
// Android 에서 업데이트를 켠다 (APK 로 배포하는 앱만). 받은 APK를 네이티브(AppUpdate.kt)가 시스템 설치 화면에
// 넘긴다. 같은 키로 서명한 APK만 덮어 설치된다.

import 'dart:io';

import 'package:app_updater/app_updater.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

const _channel = MethodChannel('app_update');

/// `UpdateService.create(installer:)` 에 넘긴다.
UpdateInstaller androidUpdateInstaller() => AndroidInstaller(
      openPackageInstaller: (path) => _channel.invokeMethod<String>('install', {'path': path}),
    );

/// `UpdateService.create(tempRoot:)` 에 넘긴다. FileProvider 가 내주는 폴더(app_update_paths.xml)와 같아야 한다.
Future<Directory> androidUpdateDirectory() async => Directory('${(await getTemporaryDirectory()).path}/app_updates');
