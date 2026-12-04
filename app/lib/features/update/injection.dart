import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import 'package:app/core/constants/app_constants.dart';

import 'data/datasources/app_installer_data_source.dart';
import 'data/datasources/update_remote_data_source.dart';
import 'data/repositories/update_repository_impl.dart';
import 'domain/repositories/update_repository.dart';
import 'domain/usecases/check_for_update_usecase.dart';
import 'domain/usecases/install_update_usecase.dart';
import 'presentation/cubit/update_cubit.dart';

Future<void> initUpdateFeature(GetIt sl) async {
  sl.registerLazySingleton<UpdateRepository>(
    () => UpdateRepositoryImpl(
      UpdateRemoteDataSourceImpl(
        Dio(
          BaseOptions(
            connectTimeout: AppConstants.connectTimeout,
            receiveTimeout: const Duration(seconds: 60),
          ),
        ),
        Uri.parse(AppConstants.updateFeedUrl),
      ),
      const AppInstallerDataSourceImpl(),
    ),
  );
  sl.registerFactory(() => CheckForUpdateUseCase(sl()));
  sl.registerFactory(() => InstallUpdateUseCase(sl()));
  // One instance: "Nanti" holds until the app is restarted.
  sl.registerLazySingleton(
    // Debug builds carry a placeholder version and never update.
    () => UpdateCubit(sl(), sl(), enabled: !kDebugMode),
  );
}
