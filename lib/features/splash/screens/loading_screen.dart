import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// A neutral loading screen shown for the brief moment after sign-in while the
/// router resolves whether the user is an admin (→ admin panel) or a regular
/// user (→ closet). Avoids flashing the wrong home.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: DrapeColors.paper,
      body: Center(
        child: CircularProgressIndicator(color: DrapeColors.clay),
      ),
    );
  }
}
