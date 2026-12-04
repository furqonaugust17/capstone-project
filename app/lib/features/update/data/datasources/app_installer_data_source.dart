import 'package:flutter/services.dart';

/// Talks to MainActivity.kt.
abstract class AppInstallerDataSource {
  Future<int> versionCode();

  Future<void> install(String apkPath);
}

class AppInstallerDataSourceImpl implements AppInstallerDataSource {
  static const _channel = MethodChannel('id.furqonaugust.anidraw/installer');

  const AppInstallerDataSourceImpl();

  @override
  Future<int> versionCode() async =>
      (await _channel.invokeMethod<int>('versionCode'))!;

  @override
  Future<void> install(String apkPath) =>
      _channel.invokeMethod<void>('install', {'path': apkPath});
}
