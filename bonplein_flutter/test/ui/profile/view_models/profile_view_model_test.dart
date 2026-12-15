import 'package:bonplein_flutter/ui/profile/view_models/profile_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late ProfileViewModel viewModel;

  setUp(() {
    repository = FakeAuthRepository();
    viewModel = ProfileViewModel(authRepository: repository);
  });

  tearDown(() => viewModel.dispose());

  group('connexion', () {
    test('avec le bon mot de passe on est connecté', () async {
      await viewModel.soumettre(
        'a@b.fr',
        FakeAuthRepository.motDePasseValide,
        '',
        '',
      );

      expect(viewModel.estConnecte, isTrue);
      expect(viewModel.erreur, isNull);
      expect(viewModel.chargement, isFalse);
    });

    test("un mauvais mot de passe affiche l'erreur du serveur", () async {
      await viewModel.soumettre('a@b.fr', 'faux', '', '');

      expect(viewModel.estConnecte, isFalse);
      expect(viewModel.erreur, 'E-mail ou mot de passe incorrect');
    });
  });

  group('inscription', () {
    setUp(() => viewModel.basculerMode());

    test('crée le compte avec le prénom et le nom', () async {
      await viewModel.soumettre('a@b.fr', '12345678', 'Dupont', 'Jean');

      expect(viewModel.utilisateur?.nom, 'Jean Dupont');
    });

    test('une adresse déjà prise affiche une erreur', () async {
      await viewModel.soumettre(
        FakeAuthRepository.emailDejaPris,
        '12345678',
        'Dupont',
        'Jean',
      );

      expect(viewModel.erreur, 'Cette adresse e-mail est déjà utilisée');
    });

    test('le mot de passe doit faire 8 caractères', () {
      expect(viewModel.validerMotDePasse('1234567'), '8 caractères minimum');
      expect(viewModel.validerMotDePasse('12345678'), isNull);
    });
  });

  test('la déconnexion oublie l’utilisateur', () async {
    await viewModel.soumettre(
      'a@b.fr',
      FakeAuthRepository.motDePasseValide,
      '',
      '',
    );

    await viewModel.deconnecter();

    expect(viewModel.estConnecte, isFalse);
    expect(repository.deconnexions, 1);
  });

  test("l'e-mail est validé avant l'envoi", () {
    expect(viewModel.validerEmail(''), 'Entrez votre adresse e-mail');
    expect(viewModel.validerEmail('pas-un-mail'), 'Adresse e-mail invalide');
    expect(viewModel.validerEmail(' a@b.fr '), isNull);
  });
}
