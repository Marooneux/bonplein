import 'package:bonplein_flutter/config/dependencies.dart';
import 'package:bonplein_flutter/routing/routes.dart';
import 'package:bonplein_flutter/ui/map/map_screen.dart';
import 'package:bonplein_flutter/ui/core/widgets/scaffold_with_nav_bar.dart';
import 'package:bonplein_flutter/ui/notifications/notifications_screen.dart';
import 'package:bonplein_flutter/ui/profile/profile_screen.dart';
import 'package:bonplein_flutter/ui/trips/trips_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Routeur de l'application. Les écrans reçoivent leurs dépendances de [deps].
GoRouter buildRouter(AppDependencies deps) {
  // Un Navigator par onglet : les pages ouvertes avec Navigator.push restent
  // dans l'onglet, et toucher l'onglet ouvert revient à sa première page.
  final brancheKeys = [for (var i = 0; i < 4; i++) GlobalKey<NavigatorState>()];

  return GoRouter(
    initialLocation: Routes.map,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => ScaffoldWithNavBar(
          navigationShell: navigationShell,
          brancheKeys: brancheKeys,
        ),
        branches: [
          StatefulShellBranch(
            navigatorKey: brancheKeys[0],
            routes: [
              GoRoute(
                path: Routes.map,
                builder: (context, state) => MapScreen(
                  stationRepository: deps.stationRepository,
                  geocoding: deps.geocoding,
                  location: deps.location,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: brancheKeys[1],
            routes: [
              GoRoute(
                path: Routes.trips,
                builder: (context, state) => const TripsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: brancheKeys[2],
            routes: [
              GoRoute(
                path: Routes.notifications,
                builder: (context, state) => const NotificationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: brancheKeys[3],
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (context, state) =>
                    ProfileScreen(authRepository: deps.authRepository),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
