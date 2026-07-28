import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../supabase/admin_status.dart';
import '../supabase/auth_repository.dart';
import '../supabase/go_router_refresh.dart';
import '../../features/splash/screens/loading_screen.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../../features/closet/screens/add_item_screen.dart';
import '../../features/closet/screens/closet_screen.dart';
import '../../features/closet/screens/item_detail_screen.dart';
import '../../features/admin/screens/admin_screen.dart';
import '../../features/auth/screens/auth_screen.dart';
import '../../features/explore/screens/explore_screen.dart';
import '../../features/landing/screens/landing_screen.dart';
import '../../features/legal/screens/contact_screen.dart';
import '../../features/legal/screens/disclaimer_screen.dart';
import '../../features/legal/screens/privacy_policy_screen.dart';
import '../../features/legal/screens/terms_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/pack/screens/pack_screen.dart';
import '../../features/plan/screens/plan_screen.dart';
import '../../features/plan/screens/trip_detail_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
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

/// Detail / forward-push screens slide in from the right while the page behind
/// parallaxes away — the native push the system back-swipe mirrors.
CustomTransitionPage<void> _pushPage(Widget child) => CustomTransitionPage<void>(
      child: child,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final enter = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        final exit = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(enter),
          child: SlideTransition(
            position: Tween<Offset>(begin: Offset.zero, end: const Offset(-0.25, 0)).animate(exit),
            child: child,
          ),
        );
      },
    );

/// The app router, exposed as a provider so future auth redirects can read
/// Riverpod state via `ref`.
final goRouterProvider = Provider<GoRouter>((ref) {
  final auth = AuthRepository.instance;

  // Keep admin status in sync with auth so the redirect can gate on it. The
  // status is resolved asynchronously; until it's known the redirect parks the
  // user on a loading screen, then re-runs when it flips (via the listenable).
  final authRefresh = GoRouterRefreshStream(auth.changes);
  final authSub = auth.changes.listen((_) {
    if (auth.isLoggedIn) {
      AdminStatus.instance.refresh();
    } else {
      AdminStatus.instance.reset();
    }
  });
  if (auth.isLoggedIn) AdminStatus.instance.refresh(); // existing session at startup
  ref.onDispose(() {
    authSub.cancel();
    authRefresh.dispose();
  });

  return GoRouter(
    navigatorKey: _rootKey,
    // The animated splash is an app-only experience; on web we open straight to
    // the marketing landing page.
    initialLocation: kIsWeb ? Routes.landing : Routes.splash,
    // Re-run redirects whenever the user signs in / out OR admin status resolves.
    refreshListenable: Listenable.merge([authRefresh, AdminStatus.instance]),
    redirect: (context, state) {
      final loggedIn = auth.isLoggedIn;
      final loc = state.matchedLocation;

      // Legal / info pages are always public — viewable by anyone, signed in or
      // not, so neither the auth gate nor the admin lock should redirect them.
      const legal = {Routes.privacy, Routes.terms, Routes.disclaimer, Routes.contact};
      if (legal.contains(loc)) return null;

      // Screens reachable without a session (incl. public legal/info pages).
      const open = {
        Routes.splash,
        Routes.landing,
        Routes.auth,
        Routes.onboarding,
        Routes.privacy,
        Routes.terms,
        Routes.disclaimer,
        Routes.contact,
      };

      if (!loggedIn) {
        return open.contains(loc) ? null : Routes.auth;
      }

      // Logged in. Admins get an admin-only experience; everyone else uses the
      // normal app.
      final isAdmin = AdminStatus.instance.isAdmin;
      if (isAdmin == null) {
        // Status still resolving — hold on the loading screen.
        return loc == Routes.loading ? null : Routes.loading;
      }
      if (isAdmin) {
        // Admins only ever see the admin panel — no closet / profile.
        return loc == Routes.admin ? null : Routes.admin;
      }
      // Non-admin. On web, Drape is an admin-only portal: sign the user out and
      // send them back to the landing page (which points to the mobile app).
      if (kIsWeb) {
        auth.signOut();
        return Routes.landing;
      }
      // On mobile, a normal user uses the app; just block admin/transient routes.
      if (loc == Routes.admin || loc == Routes.loading || loc == Routes.auth) {
        return Routes.closet;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        pageBuilder: (_, _) => _page(const SplashScreen()),
      ),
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
      // Public legal / info pages.
      GoRoute(path: Routes.privacy, pageBuilder: (_, _) => _page(const PrivacyPolicyScreen())),
      GoRoute(path: Routes.terms, pageBuilder: (_, _) => _page(const TermsScreen())),
      GoRoute(path: Routes.disclaimer, pageBuilder: (_, _) => _page(const DisclaimerScreen())),
      GoRoute(path: Routes.contact, pageBuilder: (_, _) => _page(const ContactScreen())),
      // Transient loading screen shown while admin status resolves after login.
      GoRoute(
        path: Routes.loading,
        pageBuilder: (_, _) => _page(const LoadingScreen()),
      ),
      // Admin panel: admins are routed here exclusively (see redirect). The
      // admin RPC also enforces the is_admin check server-side.
      GoRoute(
        path: Routes.admin,
        parentNavigatorKey: _rootKey,
        pageBuilder: (_, _) => _page(const AdminScreen()),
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
                GoRoute(path: Routes.addItem, pageBuilder: (_, _) => _pushPage(const AddItemScreen())),
                GoRoute(
                  path: Routes.itemDetail,
                  pageBuilder: (_, state) =>
                      _pushPage(ItemDetailScreen(itemId: state.pathParameters['id']!)),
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
                GoRoute(path: Routes.styleMe, pageBuilder: (_, _) => _pushPage(const StyleMeScreen())),
                GoRoute(path: Routes.explore, pageBuilder: (_, _) => _pushPage(const ExploreScreen())),
                GoRoute(path: Routes.shop, pageBuilder: (_, _) => _pushPage(const ShopScreen())),
                GoRoute(path: Routes.wishlist, pageBuilder: (_, _) => _pushPage(const WishlistScreen())),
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
                GoRoute(path: Routes.recap, pageBuilder: (_, _) => _pushPage(const RecapScreen())),
              ],
            ),
          ]),
          // Profile
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              pageBuilder: (_, _) => _page(const ProfileScreen()),
              routes: [
                GoRoute(path: Routes.settings, pageBuilder: (_, _) => _pushPage(const SettingsScreen())),
                GoRoute(path: Routes.editProfile, pageBuilder: (_, _) => _pushPage(const EditProfileScreen())),
                GoRoute(
                  path: Routes.plan,
                  pageBuilder: (_, _) => _pushPage(const PlanScreen()),
                  routes: [
                    GoRoute(
                      path: Routes.tripDetail,
                      pageBuilder: (_, state) =>
                          _pushPage(TripDetailScreen(tripId: state.pathParameters['id']!)),
                    ),
                    GoRoute(
                      path: Routes.pack,
                      pageBuilder: (_, state) =>
                          _pushPage(PackScreen(tripId: state.pathParameters['id']!)),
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
