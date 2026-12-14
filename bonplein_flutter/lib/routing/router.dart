import 'package:bonplein_flutter/routing/routes.dart';
import 'package:bonplein_flutter/ui/carte/carte_screen.dart';
import 'package:bonplein_flutter/ui/core/widgets/scaffold_with_nav_bar.dart';
import 'package:bonplein_flutter/ui/notifications/notifications_screen.dart';
import 'package:bonplein_flutter/ui/page5_Profile/profile_page.dart';
import 'package:bonplein_flutter/ui/trejets/trajets_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Un Navigator par onglet : les pages ouvertes avec Navigator.push restent
/// dans l'onglet, et toucher l'onglet ouvert revient à sa première page.
final _brancheKeys = [for (var i = 0; i < 4; i++) GlobalKey<NavigatorState>()];

final router = GoRouter(
  initialLocation: Routes.carte,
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
              path: Routes.carte,
              builder: (context, state) => const CarteScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _brancheKeys[1],
          routes: [
            GoRoute(
              path: Routes.trajets,
              builder: (context, state) => const TrajetsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _brancheKeys[2],
          routes: [
            GoRoute(
              path: Routes.notifications,
              builder: (context, state) => const NotificationScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _brancheKeys[3],
          routes: [
            GoRoute(
              path: Routes.profil,
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
      ],
    ),
  ],
);
