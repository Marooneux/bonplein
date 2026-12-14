import 'package:bonplein_flutter/ui/core/widgets/app_navigation_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({
    required this.navigationShell,
    required this.brancheKeys,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  /// Navigator de chaque onglet, dans l'ordre des branches
  final List<GlobalKey<NavigatorState>> brancheKeys;

  void _onDestinationSelected(int index) {
    if (index == navigationShell.currentIndex) {
      // Toucher l'onglet déjà ouvert revient à sa première page.
      brancheKeys[index].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    navigationShell.goBranch(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
      ),
    );
  }
}
