import 'package:flutter/material.dart';

class ProfileMenuItem extends StatelessWidget {
  const ProfileMenuItem({
    required this.icone,
    required this.titre,
    required this.sousTitre,
    this.onTap,
    super.key,
  });

  final IconData icone;
  final String titre;
  final String sousTitre;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      // Pastille avec l'icône
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icone, color: scheme.onSecondaryContainer, size: 20),
      ),
      title: Text(titre),
      subtitle: Text(sousTitre),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
