import '../entities/app_release.dart';
import '../repositories/update_repository.dart';

class InstallUpdateUseCase {
  final UpdateRepository _repository;

  const InstallUpdateUseCase(this._repository);

  Future<void> call(
    AppRelease release, {
    required void Function(double progress) onProgress,
  }) => _repository.install(release, onProgress: onProgress);
}
