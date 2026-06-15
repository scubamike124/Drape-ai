import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/closet/screens/add_item_screen.dart';
import '../../features/closet/screens/closet_screen.dart';
import '../../features/closet/screens/item_detail_screen.dart';
import '../../features/auth/screens/auth_screen.dart';
import '../../features/explore/screens/explore_screen.dart';
import '../../features/landing/screens/landing_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/pack/screens/pack_screen.dart';
import '../../features/plan/screens/plan_screen.dart';
import '../../features/plan/screens/trip_detail_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/recap/screens/recap_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/shop/screens/shop_screen.dart';
import '../../features/style_dna/screens/style_dna_screen.dart';
import '../../features/style_me/screens/style_me_screen.dart';
import '../../features/today/screens/today_screen.dart';
import '../../features/tryon/screens/tryon_screen.dart';
import '../../features/wishlist/screens/wishlist_screen.dart';
import 'app_shell.dart';
import 'routes.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Pages fade + rise slightly on navigation for a softer transition.
CustomTransitionPage<void> _page(Widget child) => CustomTransitionPage<void>(
      child: child,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
    );

/// The app router, exposed as a provider so future auth redirects can read
/// Riverpod state via `ref`.
final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.landing,
    routes: [
      GoRoute(
        path: Routes.landing,
        pageBuilder: (_, _) => _page(const LandingScreen()),
      ),
      GoRoute(
        path: Routes.auth,
        pageBuilder: (_, state) {
          final mode = state.uri.queryParameters['mode'] == 'signup'
              ? AuthMode.signUp
              : AuthMode.signIn;
          return _page(AuthScreen(initialMode: mode));
        },
      ),
      GoRoute(
        path: Routes.onboarding,
        pageBuilder: (_, _) => _page(const OnboardingScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => ScaffoldWithNavBar(navigationShell: shell),
        branches: [
          // Closet
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.closet,
              pageBuilder: (_, _) => _page(const ClosetScreen()),
              routes: [
                GoRoute(path: Routes.addItem, pageBuilder: (_, _) => _page(const AddItemScreen())),
                GoRoute(
                  path: Routes.itemDetail,
                  pageBuilder: (_, state) =>
                      _page(ItemDetailScreen(itemId: state.pathParameters['id']!)),
                ),
              ],
            ),
          ]),
          // Outfits
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.outfits,
              pageBuilder: (_, _) => _page(const TodayScreen()),
              routes: [
                GoRoute(path: Routes.styleMe, pageBuilder: (_, _) => _page(const StyleMeScreen())),
                GoRoute(path: Routes.explore, pageBuilder: (_, _) => _page(const ExploreScreen())),
                GoRoute(path: Routes.shop, pageBuilder: (_, _) => _page(const ShopScreen())),
                GoRoute(path: Routes.wishlist, pageBuilder: (_, _) => _page(const WishlistScreen())),
              ],
            ),
          ]),
          // Try-On
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.tryOn, pageBuilder: (_, _) => _page(const TryOnScreen())),
          ]),
          // DNA
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.dna,
              pageBuilder: (_, _) => _page(const StyleDnaScreen()),
              routes: [
                GoRoute(path: Routes.recap, pageBuilder: (_, _) => _page(const RecapScreen())),
              ],
            ),
          ]),
          // Profile
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              pageBuilder: (_, _) => _page(const ProfileScreen()),
              routes: [
                GoRoute(path: Routes.settings, pageBuilder: (_, _) => _page(const SettingsScreen())),
                GoRoute(
                  path: Routes.plan,
                  pageBuilder: (_, _) => _page(const PlanScreen()),
                  routes: [
                    GoRoute(
                      path: Routes.tripDetail,
                      pageBuilder: (_, state) =>
                          _page(TripDetailScreen(tripId: state.pathParameters['id']!)),
                    ),
                    GoRoute(
                      path: Routes.pack,
                      pageBuilder: (_, state) =>
                          _page(PackScreen(tripId: state.pathParameters['id']!)),
                    ),
                  ],
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
});
