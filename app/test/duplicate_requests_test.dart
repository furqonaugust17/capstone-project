import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/animal/domain/entities/animal_entity.dart';
import 'package:app/features/auth/domain/entities/user_entity.dart';
import 'package:app/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:app/features/auth/domain/usecases/login_usecase.dart';
import 'package:app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:app/features/auth/domain/usecases/register_usecase.dart';
import 'package:app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:app/features/auth/presentation/bloc/auth_event.dart';
import 'package:app/features/game_session/data/services/game_scoring_service.dart';
import 'package:app/features/game_session/domain/entities/game_session_entity.dart';
import 'package:app/features/game_session/domain/usecases/get_game_history_usecase.dart';
import 'package:app/features/game_session/domain/usecases/submit_game_result_usecase.dart';
import 'package:app/features/game_session/presentation/bloc/history/history_cubit.dart';
import 'package:app/features/game_session/presentation/bloc/submit/submit_game_cubit.dart';
import 'package:app/features/inventory/domain/usecases/equip_item_usecase.dart';
import 'package:app/features/inventory/domain/usecases/get_my_inventory_usecase.dart';
import 'package:app/features/inventory/domain/usecases/get_purchase_history_usecase.dart';
import 'package:app/features/inventory/domain/usecases/unequip_item_usecase.dart';
import 'package:app/features/inventory/presentation/bloc/inventory_cubit.dart';
import 'package:app/features/ml_model/domain/entities/ml_model_entity.dart';
import 'package:app/features/ml_model/domain/usecases/get_active_model_usecase.dart';
import 'package:app/features/purchase/domain/entities/purchase_history_entity.dart';
import 'package:app/features/purchase/domain/usecases/buy_item_usecase.dart';
import 'package:app/features/purchase/presentation/bloc/purchase_cubit.dart';
import 'package:app/core/network/models/paginated_response.dart';

/// Records every request and leaves it pending.
class _Requests<T> {
  final pending = <Completer<T>>[];

  Future<T> send() {
    pending.add(Completer<T>());
    return pending.last.future;
  }

  int get count => pending.length;
}

class _GetMyInventoryUseCase extends Fake implements GetMyInventoryUseCase {}

class _GetPurchaseHistoryUseCase extends Fake
    implements GetPurchaseHistoryUseCase {}

class _UnequipItemUseCase extends Fake implements UnequipItemUseCase {}

class _SubmitGameResultUseCase extends Fake
    implements SubmitGameResultUseCase {}

class _CheckAuthStatusUseCase extends Fake implements CheckAuthStatusUseCase {}

class _LogoutUseCase extends Fake implements LogoutUseCase {}

class _ActiveModel extends _Requests<MLModelEntity>
    implements GetActiveModelUseCase {
  @override
  Future<MLModelEntity> call() => send();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Buy extends _Requests<PurchaseHistoryEntity> implements BuyItemUseCase {
  @override
  Future<PurchaseHistoryEntity> call(String itemId) => send();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Equip extends _Requests<void> implements EquipItemUseCase {
  @override
  Future<void> call(String itemId, String category) => send();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _History extends _Requests<PaginatedResponse<GameSessionEntity>>
    implements GetGameHistoryUseCase {
  @override
  Future<PaginatedResponse<GameSessionEntity>> call({
    int page = 1,
    int limit = 10,
  }) => send();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Login extends _Requests<UserEntity> implements LoginUseCase {
  @override
  Future<UserEntity> call({required String email, required String password}) =>
      send();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Register extends _Requests<UserEntity> implements RegisterUseCase {
  @override
  Future<UserEntity> call({
    required String username,
    required String email,
    required String password,
    String? displayName,
  }) => send();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test(
    'a game result is submitted once, and again only after failing',
    () async {
      final model = _ActiveModel();
      final cubit = SubmitGameCubit(
        _SubmitGameResultUseCase(),
        model,
        GameScoringService(),
      );
      Future<void> submit() => cubit.submitResult(
        animal: const AnimalEntity(
          id: '1',
          name: 'Ikan',
          difficulty: 'EASY',
          drawingTips: [],
          isActive: true,
          baseScore: 10,
        ),
        predictionLabel: 'Ikan',
        confidenceScore: 1,
        drawingDuration: 5,
        startedAt: DateTime(2026),
      );

      unawaited(submit());
      unawaited(submit());
      expect(model.count, 1);

      model.pending.first.completeError(Exception('offline'));
      await _settle();
      unawaited(submit());
      expect(model.count, 2);
    },
  );

  test('an item is bought once', () {
    final buy = _Buy();
    final cubit = PurchaseCubit(buy);
    unawaited(cubit.buyItem('1'));
    unawaited(cubit.buyItem('1'));
    expect(buy.count, 1);
  });

  test('an item is equipped once', () {
    final equip = _Equip();
    final cubit = InventoryCubit(
      _GetMyInventoryUseCase(),
      _GetPurchaseHistoryUseCase(),
      equip,
      _UnequipItemUseCase(),
    );
    unawaited(cubit.equipItem('1', 'frame'));
    unawaited(cubit.equipItem('1', 'frame'));
    expect(equip.count, 1);
  });

  test('a history page is requested once while it is loading', () async {
    final history = _History();
    final cubit = HistoryCubit(history);
    unawaited(cubit.fetchHistory());
    unawaited(cubit.fetchHistory());
    expect(history.count, 1);

    history.pending.first.completeError(Exception('offline'));
    await _settle();
    unawaited(cubit.fetchHistory());
    expect(history.count, 2);
  });

  test('login and register are sent once', () async {
    for (final event in [
      const AuthLoginRequested(email: 'a@b.co', password: 'rahasia'),
      const AuthRegisterRequested(
        username: 'sam',
        email: 'a@b.co',
        password: 'rahasia',
      ),
    ]) {
      final login = _Login();
      final register = _Register();
      final bloc = AuthBloc(
        checkAuthStatusUseCase: _CheckAuthStatusUseCase(),
        loginUseCase: login,
        registerUseCase: register,
        logoutUseCase: _LogoutUseCase(),
      );
      bloc
        ..add(event)
        ..add(event);
      await _settle();
      expect(login.count + register.count, 1, reason: '$event');
    }
  });
}
