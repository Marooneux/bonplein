import 'package:bonplein_flutter/data/repositories/auth_repository.dart';
import 'package:bonplein_flutter/domain/models/utilisateur.dart';

/// Faux repository d'authentification, sans réseau
class FakeAuthRepository implements AuthRepository {
  static const motDePasseValide = 'password123';
  static const emailDejaPris = 'deja@pris.com';

  int deconnexions = 0;

  @override
  Future<Utilisateur> connexion(String email, String motDePasse) async {
    if (motDePasse != motDePasseValide) {
      throw const AuthException('E-mail ou mot de passe incorrect');
    }
    return Utilisateur(
      email: email,
      nom: 'Thomas Martin',
      membreDepuis: DateTime(2024, 3),
    );
  }

  @override
  Future<Utilisateur> inscription(
    String email,
    String motDePasse,
    String nom,
    String prenom, {
    String? ville,
  }) async {
    if (email == emailDejaPris) {
      throw const AuthException('Cette adresse e-mail est déjà utilisée');
    }
    return Utilisateur(
      email: email,
      nom: '$prenom $nom',
      membreDepuis: DateTime(2026),
      ville: ville,
    );
  }

  @override
  Future<void> deconnexion() async => deconnexions++;
}
