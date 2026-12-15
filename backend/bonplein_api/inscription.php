<?php
require __DIR__ . '/config.php';
$d = corps();

$email = trim($d['email'] ?? '');
$mdp = $d['mot_de_passe'] ?? '';
$nom = trim($d['nom'] ?? '');
$prenom = trim($d['prenom'] ?? '');
$ville = trim($d['ville'] ?? '') ?: null; // facultative : null si vide

if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($mdp) < 8 || $nom === '' || $prenom === '') {
    reponse(400, ['message' => 'Données invalides']);
}

$pdo = db();
$stmt = $pdo->prepare('SELECT id FROM utilisateurs WHERE email = ?');
$stmt->execute([$email]);
if ($stmt->fetch()) {
    reponse(409, ['message' => 'Cette adresse e-mail est déjà utilisée']);
}

$pdo->prepare(
    'INSERT INTO utilisateurs (email, mot_de_passe_hash, nom, prenom, ville) VALUES (?, ?, ?, ?, ?)'
)->execute([$email, password_hash($mdp, PASSWORD_DEFAULT), $nom, $prenom, $ville]);

$stmt = $pdo->prepare('SELECT * FROM utilisateurs WHERE id = ?');
$stmt->execute([$pdo->lastInsertId()]);
reponse(201, utilisateurJson($stmt->fetch(PDO::FETCH_ASSOC)));