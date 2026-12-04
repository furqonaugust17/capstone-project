import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_release.dart';
import '../../domain/usecases/check_for_update_usecase.dart';
import '../../domain/usecases/install_update_usecase.dart';

part 'update_state.dart';

class UpdateCubit extends Cubit<UpdateState> {
  final CheckForUpdateUseCase _check;
  final InstallUpdateUseCase _install;
  final bool enabled;
  bool _checked = false;

  UpdateCubit(this._check, this._install, {this.enabled = true})
    : super(const UpdateNone());

  /// Asks the server once per app run; a failed attempt may be repeated.
  Future<void> checkOnce() async {
    if (!enabled || _checked) return;
    _checked = true;
    try {
      final update = await _check();
      if (update != null) emit(UpdateOffered(update));
    } catch (error) {
      // Offline or a bad feed must never get in the way of playing.
      _checked = false;
      debugPrint('UpdateCubit.checkOnce: $error');
    }
  }

  Future<void> install() async {
    final current = state;
    if (current is! UpdateOffered || current.progress != null) return;
    final update = current.update;
    emit(UpdateOffered(update, progress: 0));
    try {
      var shown = 0;
      await _install(
        update.release,
        onProgress: (progress) {
          // One rebuild per percent is plenty.
          final percent = (progress * 100).floor();
          if (percent <= shown) return;
          shown = percent;
          emit(UpdateOffered(update, progress: progress));
        },
      );
      emit(UpdateOffered(update));
    } catch (error) {
      debugPrint('UpdateCubit.install: $error');
      emit(
        UpdateOffered(
          update,
          error: 'Gagal mengunduh pembaruan. Periksa internet lalu coba lagi.',
        ),
      );
    }
  }

  void dismiss() {
    final current = state;
    if (current is UpdateOffered &&
        !current.update.isMandatory &&
        current.progress == null) {
      emit(const UpdateNone());
    }
  }
}
