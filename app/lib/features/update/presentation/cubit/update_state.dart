part of 'update_cubit.dart';

sealed class UpdateState extends Equatable {
  const UpdateState();

  @override
  List<Object?> get props => [];
}

class UpdateNone extends UpdateState {
  const UpdateNone();
}

class UpdateOffered extends UpdateState {
  final AppUpdate update;

  /// Set while downloading, 0..1.
  final double? progress;
  final String? error;

  const UpdateOffered(this.update, {this.progress, this.error});

  @override
  List<Object?> get props => [update, progress, error];
}
