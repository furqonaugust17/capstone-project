import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:app/core/theme/app_theme.dart';
import 'package:app/features/auth/domain/entities/user_entity.dart';
import 'package:app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:app/features/auth/presentation/bloc/auth_event.dart';
import 'package:app/features/auth/presentation/bloc/auth_state.dart';

class FakeAuthBloc extends Cubit<AuthState> implements AuthBloc {
  FakeAuthBloc([super.initialState = const Authenticated(longNameUser)]);

  final events = <AuthEvent>[];

  @override
  void add(AuthEvent event) => events.add(event);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const longNameUser = UserEntity(
  id: '1',
  username: 'samsudin',
  email: 'sam@example.com',
  displayName: 'Samsudin Panjang Sekali Namanya',
  totalPoint: 1234567,
  role: 'USER',
);

/// The app theme plus a fake signed-in user around [child].
Widget testApp(Widget child, {FakeAuthBloc? auth, double textScale = 1}) {
  return BlocProvider<AuthBloc>.value(
    value: auth ?? FakeAuthBloc(),
    child: MaterialApp(
      theme: AppTheme.light(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: child,
    ),
  );
}
