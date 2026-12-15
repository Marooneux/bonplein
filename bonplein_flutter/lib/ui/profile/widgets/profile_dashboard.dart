import 'package:bonplein_flutter/domain/models/utilisateur.dart';
import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/ui/profile/widgets/profile_header.dart';
import 'package:bonplein_flutter/ui/profile/widgets/profile_menu_item.dart';
import 'package:bonplein_flutter/ui/profile/widgets/stat_card.dart';
import 'package:flutter/material.dart';

class ProfileDashboard extends StatelessWidget {
  const ProfileDashboard({
    super.key,
    required this.utilisateur,
    required this.onDeconnexion,
  });

  final Utilisateur utilisateur;
  final VoidCallback onDeconnexion;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.sm),
        children: [
          Text('Profil', style: textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),

          ProfileHeader(
            nom: utilisateur.nom,
            membreDepuis: _formaterMembreDepuis(utilisateur.membreDepuis),
            badge: utilisateur.estContributeurActif
                ? 'Contributeur actif'
                : null,
            ville: utilisateur.ville,
          ),
          const SizedBox(height: AppSpacing.md),

          // Statistiques : 3 cartes de même largeur
          Row(
            children: [
              Expanded(
                child: StatCard(
                  valeur: '${utilisateur.signalements}',
                  label: 'Signalements',
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: StatCard(
                  valeur: '${utilisateur.kmEconomises.round()}',
                  label: 'Km économisés',
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: StatCard(
                  valeur: '${_formaterEuros(utilisateur.economies)}€',
                  label: 'Économisés',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Menu
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ProfileMenuItem(
                  icone: Icons.directions_car_outlined,
                  titre: 'Mon véhicule',
                  sousTitre: 'Renault Clio · SP95 · 6.8 L/100',
                  onTap: () {},
                ),
                const Divider(),
                ProfileMenuItem(
                  icone: Icons.notifications_none,
                  titre: 'Préférences de notifications',
                  sousTitre: '3 alertes actives',
                  onTap: () {},
                ),
                const Divider(),
                ProfileMenuItem(
                  icone: Icons.shield_outlined,
                  titre: 'Confidentialité',
                  sousTitre: 'Données et localisation',
                  onTap: () {},
                ),
                const Divider(),
                ProfileMenuItem(
                  icone: Icons.star_outline,
                  titre: 'Contribuer à la communauté',
                  sousTitre: 'Signalements et avis',
                  onTap: () {},
                ),
                const Divider(),
                ProfileMenuItem(
                  icone: Icons.settings_outlined,
                  titre: 'Paramètres',
                  sousTitre: 'Apparence, unités',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Déconnexion
          OutlinedButton.icon(
            onPressed: onDeconnexion,
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Se déconnecter'),
          ),
          const SizedBox(height: AppSpacing.sm),

          Text(
            'BonPlein v2.4.1 · Données MAJ en temps réel',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: scheme.outline),
          ),
        ],
      ),
    );
  }
}

String _formaterMembreDepuis(DateTime date) {
  const mois = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];
  return 'Membre depuis ${mois[date.month - 1]} ${date.year}';
}

String _formaterEuros(double montant) =>
    montant.toStringAsFixed(2).replaceAll('.', ',');
