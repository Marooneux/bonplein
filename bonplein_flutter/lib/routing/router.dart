import 'package:bonplein_flutter/routing/routes.dart';
import 'package:bonplein_flutter/ui/map/map_screen.dart';
import 'package:bonplein_flutter/ui/core/widgets/scaffold_with_nav_bar.dart';
import 'package:bonplein_flutter/ui/notifications/notifications_screen.dart';
import 'package:bonplein_flutter/ui/profile/profile_screen.dart';
import 'package:bonplein_flutter/ui/trips/trips_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Un Navigator par onglet : les pages ouvertes avec Navigator.push restent
/// dans l'onglet, et toucher l'onglet ouvert revient à sa première page.
final _brancheKeys = [for (var i = 0; i < 4; i++) GlobalKey<NavigatorState>()];

final router = GoRouter(
  initialLocation: Routes.map,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => ScaffoldWithNavBar(
        navigationShell: navigationShell,
        brancheKeys: _brancheKeys,
      ),
      branches: [
        StatefulShellBranch(
          navigatorKey: _brancheKeys[0],
          routes: [
            GoRoute(
              path: Routes.map,
              builder: (context, state) => const MapScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _brancheKeys[1],
          routes: [
            GoRoute(
              path: Routes.trips,
              builder: (context, state) => const TripsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _brancheKeys[2],
          routes: [
            GoRoute(
              path: Routes.notifications,
              builder: (context, state) => const NotificationsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _brancheKeys[3],
          routes: [
            GoRoute(
              path: Routes.profile,
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
