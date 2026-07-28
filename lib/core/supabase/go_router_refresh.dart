import 'dart:async';

import 'package:flutter/foundation.dart';

/// Bridges a stream (e.g. Supabase auth changes) to a [Listenable] so GoRouter
/// re-evaluates its redirects whenever the auth state changes.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
