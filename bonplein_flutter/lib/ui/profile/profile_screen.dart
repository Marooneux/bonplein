import 'package:bonplein_flutter/data/repositories/auth_repository.dart';
import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/ui/profile/view_models/profile_view_model.dart';
import 'package:bonplein_flutter/ui/profile/widgets/auth_form.dart';
import 'package:bonplein_flutter/ui/profile/widgets/profile_dashboard.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({required this.authRepository, super.key});

  final AuthRepository authRepository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Le ViewModel gère l'état (connecté ou non, chargement, erreur).
  late final _viewModel = ProfileViewModel(
    authRepository: widget.authRepository,
  );

  // Libère le ViewModel quand la page est détruite
  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ListenableBuilder redessine la page à chaque changement du ViewModel
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final utilisateur = _viewModel.utilisateur;

          // Utilisateur connecté : on affiche son profil
          if (utilisateur != null) {
            return ProfileDashboard(
              utilisateur: utilisateur,
              onDeconnexion: _viewModel.deconnecter,
            );
          }

          // Sinon : formulaire de connexion / inscription, centré et défilable
          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _buildFormulaire(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Le formulaire avec son titre, le message d'erreur et le bouton de bascule
  Widget _buildFormulaire() {
    final inscription = _viewModel.inscription; // true = créer un compte
    final erreur = _viewModel.erreur;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Titre qui change selon le mode
        Text(
          inscription ? 'Créer un compte' : 'Connexion',
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          inscription
              ? 'Enregistrez vos stations favorites et vos alertes.'
              : 'Content de vous revoir !',
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Bandeau d'erreur, affiché seulement s'il y a une erreur
        if (erreur != null) ...[
          Card.filled(
            margin: EdgeInsets.zero,
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(
                erreur,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        // Le formulaire. La key le recrée (champs vidés) à chaque changement de mode
        AuthForm(
          key: ValueKey(inscription),
          inscription: inscription,
          chargement: _viewModel.chargement,
          validerEmail: _viewModel.validerEmail,
          validerMotDePasse: _viewModel.validerMotDePasse,
          onSubmit: _viewModel.soumettre,
        ),
        const SizedBox(height: AppSpacing.sm),

        // Bouton pour passer de « connexion » à « inscription » et inversement
        TextButton(
          onPressed: _viewModel.basculerMode,
          child: Text(
            inscription
                ? 'Déjà un compte ? Se connecter'
                : "Pas de compte ? S'inscrire",
          ),
        ),
      ],
    );
  }
}
