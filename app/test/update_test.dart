import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/update/data/datasources/update_remote_data_source.dart';
import 'package:app/features/update/data/models/app_release_model.dart';
import 'package:app/features/update/domain/entities/app_release.dart';
import 'package:app/features/update/domain/repositories/update_repository.dart';
import 'package:app/features/update/domain/usecases/check_for_update_usecase.dart';
import 'package:app/features/update/domain/usecases/install_update_usecase.dart';
import 'package:app/features/update/presentation/cubit/update_cubit.dart';
import 'package:app/features/update/presentation/widgets/update_gate.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

final _feed = Uri.parse('https://files.test/releases/latest.json');
final _apk = Uint8List.fromList(List.generate(2048, (i) => i % 251));

Map<String, dynamic> _json({
  String url = 'https://files.test/releases/a.apk',
  String? hash,
}) => {
  'versionName': '1.1.0',
  'versionCode': 10100,
  'minVersionCode': 10000,
  'apkUrl': url,
  'sizeBytes': _apk.length,
  'sha256': hash ?? sha256.convert(_apk).toString(),
  'notes': ['Perbaikan skor lumba-lumba dan banyak hal lain yang panjang'],
};

AppRelease _release([String? hash]) =>
    AppReleaseModel.fromJson(_json(hash: hash), feed: _feed);

class _Repository implements UpdateRepository {
  _Repository(this.installed);

  final int installed;
  int installs = 0;
  Completer<void> pending = Completer<void>();

  @override
  Future<int> installedVersionCode() async => installed;

  @override
  Future<AppRelease> latestRelease() async => _release();

  @override
  Future<void> install(
    AppRelease release, {
    required void Function(double) onProgress,
  }) {
    installs++;
    pending = Completer<void>();
    return pending.future;
  }
}

class _ApkServer implements HttpClientAdapter {
  int requests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    return ResponseBody.fromBytes(_apk, 200);
  }

  @override
  void close({bool force = false}) {}
}

UpdateCubit _cubit(_Repository repository) => UpdateCubit(
  CheckForUpdateUseCase(repository),
  InstallUpdateUseCase(repository),
);

void main() {
  test('offers only newer releases, mandatory below the minimum', () async {
    Future<AppUpdate?> check(int installed) =>
        CheckForUpdateUseCase(_Repository(installed))();
    expect(await check(10100), isNull);
    expect(await check(10200), isNull);
    expect((await check(10000))!.isMandatory, isFalse);
    expect((await check(900))!.isMandatory, isTrue);
  });

  test('refuses an APK from elsewhere or without HTTPS', () {
    for (final url in [
      'https://evil.test/a.apk',
      'http://files.test/releases/a.apk',
    ]) {
      expect(
        () => AppReleaseModel.fromJson(_json(url: url), feed: _feed),
        throwsFormatException,
      );
    }
  });

  test('keeps only a download whose checksum matches', () async {
    final directory = await Directory.systemTemp.createTemp('update');
    addTearDown(() => directory.delete(recursive: true));
    final server = _ApkServer();
    final source = UpdateRemoteDataSourceImpl(
      Dio()..httpClientAdapter = server,
      _feed,
    );
    final updates = Directory('${directory.path}/updates');

    await expectLater(
      source.download(_release('0' * 64), updates, onProgress: (_) {}),
      throwsA(isA<UpdateException>()),
    );
    expect(updates.listSync(), isEmpty);

    final file = await source.download(_release(), updates, onProgress: (_) {});
    expect(file.readAsBytesSync(), _apk);
    await source.download(_release(), updates, onProgress: (_) {});
    expect(server.requests, 2, reason: 'a verified file is reused');
  });

  testWidgets('installs once per tap and can be postponed', (tester) async {
    useScreen(tester, screenSizes[2]);
    final repository = _Repository(10000);
    await tester.pumpWidget(
      testApp(UpdateGate(cubit: _cubit(repository), child: const Scaffold())),
    );
    await tester.pump();

    await tester.tap(find.text('Perbarui'));
    await tester.tap(find.text('Perbarui'));
    await tester.pump();
    expect(repository.installs, 1);
    expect(find.text('Mengunduh 0%'), findsOneWidget);

    repository.pending.completeError(Exception('offline'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Gagal mengunduh'), findsOneWidget);

    await tester.tap(find.text('Nanti'));
    await tester.pump();
    expect(find.text('Ada versi baru!'), findsNothing);
  });

  testWidgets('a mandatory update cannot be postponed', (tester) async {
    useScreen(tester, screenSizes.first);
    await tester.pumpWidget(
      testApp(
        UpdateGate(cubit: _cubit(_Repository(1)), child: const Scaffold()),
      ),
    );
    await tester.pump();
    expect(find.text('Perbarui'), findsOneWidget);
    expect(find.text('Nanti'), findsNothing);
  });

  testFitsAllScreens(
    'update offer',
    (scale) => testApp(
      UpdateGate(cubit: _cubit(_Repository(10000)), child: const Scaffold()),
      textScale: scale,
    ),
  );
}
