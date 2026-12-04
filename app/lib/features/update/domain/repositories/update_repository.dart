import '../entities/app_release.dart';

abstract class UpdateRepository {
  Future<int> installedVersionCode();

  Future<AppRelease> latestRelease();

  /// Downloads and verifies the APK, then opens the system installer.
  Future<void> install(
    AppRelease release, {
    required void Function(double progress) onProgress,
  });
}
