import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/splash/presentation/bloc/splash_cubit.dart';
import 'package:app/features/splash/presentation/bloc/splash_state.dart';
import 'package:app/features/splash/presentation/pages/splash_page.dart';
import 'package:app/injection/injection.dart';

import 'support/fakes.dart';
import 'support/screen.dart';

class _FakeSplashCubit extends Cubit<SplashState> implements SplashCubit {
  _FakeSplashCubit(super.initialState);

  @override
  Future<void> initializeApp() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final state in [
    const SplashLoading('Mempersiapkan AI Model...'),
    SplashError('Koneksi ke server gagal. ' * 4),
  ]) {
    group('${state.runtimeType}', () {
      setUp(() async {
        await di.reset();
        di.registerFactory<SplashCubit>(() => _FakeSplashCubit(state));
      });

      testFitsAllScreens(
        'splash',
        (scale) => testApp(const SplashPage(), textScale: scale),
      );
    });
  }
}
