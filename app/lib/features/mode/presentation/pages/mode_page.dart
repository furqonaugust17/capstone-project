import 'package:flutter/material.dart';
import 'package:app/features/mode/presentation/sections/mode_scene_section.dart';

import 'package:app/shared/widgets/custom_app_bar.dart';

class ModePage extends StatelessWidget {
  final dynamic selectedAnimal;

  const ModePage({super.key, this.selectedAnimal});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Pilih Mode'),
      body: SafeArea(
        top: false,
        child: ModeSceneSection(selectedAnimal: selectedAnimal),
      ),
    );
  }
}
