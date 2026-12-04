import '../entities/app_release.dart';
import '../repositories/update_repository.dart';

class CheckForUpdateUseCase {
  final UpdateRepository _repository;

  const CheckForUpdateUseCase(this._repository);

  /// Null when the installed app is already current.
  Future<AppUpdate?> call() async {
    final installed = await _repository.installedVersionCode();
    final release = await _repository.latestRelease();
    if (release.versionCode <= installed) return null;
    return AppUpdate(
      release: release,
      isMandatory: installed < release.minVersionCode,
    );
  }
}
