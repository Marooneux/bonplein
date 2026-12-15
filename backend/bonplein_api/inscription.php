<?php
require __DIR__ . '/config.php'; // outils communs
$d = corps();                    // données envoyées par Flutter
$ville = trim($d['ville'] ?? '');
$pdo = db(); 

// AJOUT : crée l'utilisateur (le code de la base n'avait aucun INSERT)
$stmt = $pdo->prepare(
    'INSERT INTO utilisateurs (email, mot_de_passe_hash, nom, prenom, ville)
     VALUES (?, ?, ?, ?, ?)'
);
$stmt->execute([
    trim($d['email'] ?? ''),                                    // AJOUT
    password_hash($d['mot_de_passe'] ?? '', PASSWORD_DEFAULT),  // AJOUT : mot de passe haché
    trim($d['nom'] ?? ''),                                      // AJOUT
    trim($d['prenom'] ?? ''),                                   // AJOUT
    $ville === '' ? null : $ville,                              // AJOUT : la ville, NULL si vide
]);

// AJOUT : relit l'utilisateur qu'on vient de créer
$stmt = $pdo->prepare('SELECT * FROM utilisateurs WHERE id = ?');
$stmt->execute([$pdo->lastInsertId()]);

// MODIFIÉ (base : reponse(200, utilisateurJson($u));) : 201 = "créé"
reponse(201, utilisateurJson($stmt->fetch(PDO::FETCH_ASSOC)));