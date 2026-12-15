import 'package:bonplein_flutter/domain/models/utilisateur.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
}

abstract class AuthRepository {
  Future<Utilisateur> connexion(String email, String motDePasse);
  Future<Utilisateur> inscription(
    String email,
    String motDePasse,
    String nom,
    String prenom, {
    String? ville,
  });
  Future<void> deconnexion();
}
