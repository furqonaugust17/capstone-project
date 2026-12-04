import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../../domain/entities/app_release.dart';
import '../models/app_release_model.dart';

class UpdateException implements Exception {
  final String message;

  const UpdateException(this.message);

  @override
  String toString() => message;
}

abstract class UpdateRemoteDataSource {
  Future<AppRelease> fetchLatest();

  /// Returns a verified APK inside [directory].
  Future<File> download(
    AppRelease release,
    Directory directory, {
    required void Function(double progress) onProgress,
  });
}

class UpdateRemoteDataSourceImpl implements UpdateRemoteDataSource {
  /// A client without the API's auth headers.
  final Dio _dio;
  final Uri _feed;

  const UpdateRemoteDataSourceImpl(this._dio, this._feed);

  @override
  Future<AppRelease> fetchLatest() async {
    final response = await _dio.getUri<String>(
      _feed,
      options: Options(responseType: ResponseType.plain),
    );
    return AppReleaseModel.fromJson(
      jsonDecode(response.data!) as Map<String, dynamic>,
      feed: _feed,
    );
  }

  @override
  Future<File> download(
    AppRelease release,
    Directory directory, {
    required void Function(double progress) onProgress,
  }) async {
    final file = File('${directory.path}/anidraw-${release.versionCode}.apk');
    // Already downloaded, e.g. the installer was closed last time.
    if (await _matches(file, release)) return file;

    if (await directory.exists()) await directory.delete(recursive: true);
    await directory.create(recursive: true);
    await _dio.download(
      release.apkUrl,
      file.path,
      onReceiveProgress: (received, _) =>
          onProgress((received / release.sizeBytes).clamp(0.0, 1.0)),
    );
    if (!await _matches(file, release)) {
      await file.delete();
      throw const UpdateException('Berkas unduhan rusak. Coba lagi.');
    }
    return file;
  }

  Future<bool> _matches(File file, AppRelease release) async {
    if (!await file.exists()) return false;
    if (await file.length() != release.sizeBytes) return false;
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString() == release.sha256;
  }
}
