import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../domain/entities/app_release.dart';
import '../../domain/repositories/update_repository.dart';
import '../datasources/app_installer_data_source.dart';
import '../datasources/update_remote_data_source.dart';

class UpdateRepositoryImpl implements UpdateRepository {
  final UpdateRemoteDataSource _remote;
  final AppInstallerDataSource _installer;

  const UpdateRepositoryImpl(this._remote, this._installer);

  @override
  Future<int> installedVersionCode() => _installer.versionCode();

  @override
  Future<AppRelease> latestRelease() => _remote.fetchLatest();

  @override
  Future<void> install(
    AppRelease release, {
    required void Function(double progress) onProgress,
  }) async {
    // Must stay inside the folder shared by res/xml/update_paths.xml.
    final cache = await getTemporaryDirectory();
    final apk = await _remote.download(
      release,
      Directory('${cache.path}/updates'),
      onProgress: onProgress,
    );
    await _installer.install(apk.path);
  }
}
