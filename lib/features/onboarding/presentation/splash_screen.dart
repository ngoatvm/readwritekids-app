import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Shown briefly while saved data is read on launch.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: AppColors.blue)),
    );
  }
}
