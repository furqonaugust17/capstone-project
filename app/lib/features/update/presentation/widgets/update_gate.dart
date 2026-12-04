import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:app/core/theme/app_colors.dart';

import '../cubit/update_cubit.dart';
import 'update_card.dart';

/// Checks for a new version and covers [child] with the offer. Because it is
/// part of the route, it never pops up over a drawing in progress.
class UpdateGate extends StatefulWidget {
  final UpdateCubit cubit;
  final Widget child;

  const UpdateGate({super.key, required this.cubit, required this.child});

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  @override
  void initState() {
    super.initState();
    widget.cubit.checkOnce();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UpdateCubit, UpdateState>(
      bloc: widget.cubit,
      builder: (context, state) => Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (state is UpdateOffered)
            BlockSemantics(
              child: ColoredBox(
                color: AppColors.scrim,
                child: SafeArea(
                  child: UpdateCard(
                    state: state,
                    onInstall: widget.cubit.install,
                    onLater: widget.cubit.dismiss,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
