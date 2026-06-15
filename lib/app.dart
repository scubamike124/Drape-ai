import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class DrapeApp extends ConsumerWidget {
  const DrapeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    return MaterialApp.router(
      title: 'Drape',
      debugShowCheckedModeBanner: false,
      theme: buildDrapeTheme(),
      scrollBehavior: const _DrapeScrollBehavior(),
      routerConfig: router,
    );
  }
}

/// Allows click-drag scrolling with a mouse/trackpad on web & desktop.
class _DrapeScrollBehavior extends MaterialScrollBehavior {
  const _DrapeScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}
