import 'package:equatable/equatable.dart';

class AppRelease extends Equatable {
  final String versionName;
  final int versionCode;
  final int minVersionCode;
  final String apkUrl;
  final int sizeBytes;
  final String sha256;
  final List<String> notes;

  const AppRelease({
    required this.versionName,
    required this.versionCode,
    required this.minVersionCode,
    required this.apkUrl,
    required this.sizeBytes,
    required this.sha256,
    required this.notes,
  });

  @override
  List<Object?> get props => [
    versionName,
    versionCode,
    minVersionCode,
    apkUrl,
    sizeBytes,
    sha256,
    notes,
  ];
}

/// A release newer than the installed app.
class AppUpdate extends Equatable {
  final AppRelease release;
  final bool isMandatory;

  const AppUpdate({required this.release, required this.isMandatory});

  @override
  List<Object?> get props => [release, isMandatory];
}
