import '../../domain/entities/app_release.dart';

class AppReleaseModel extends AppRelease {
  const AppReleaseModel({
    required super.versionName,
    required super.versionCode,
    required super.minVersionCode,
    required super.apkUrl,
    required super.sizeBytes,
    required super.sha256,
    required super.notes,
  });

  /// Reads latest.json. The APK must come over HTTPS from the feed's own host.
  factory AppReleaseModel.fromJson(
    Map<String, dynamic> json, {
    required Uri feed,
  }) {
    final release = AppReleaseModel(
      versionName: json['versionName'] as String,
      versionCode: json['versionCode'] as int,
      minVersionCode: json['minVersionCode'] as int,
      apkUrl: json['apkUrl'] as String,
      sizeBytes: json['sizeBytes'] as int,
      sha256: json['sha256'] as String,
      notes: (json['notes'] as List).cast<String>(),
    );
    final apk = Uri.parse(release.apkUrl);
    if (apk.scheme != 'https' || apk.host != feed.host) {
      throw FormatException('Unexpected APK location: ${release.apkUrl}');
    }
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(release.sha256) ||
        release.sizeBytes <= 0) {
      throw const FormatException('Invalid APK checksum or size');
    }
    return release;
  }
}
