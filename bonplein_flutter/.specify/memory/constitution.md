<!--
Sync Impact Report
Version: placeholder scaffold -> 1.0.0
Modified principles: Core Principles -> Stack, Architecture, Nommage,
Erreurs et données, Tests
Added sections: Propre au projet, Workflow
Removed sections: none
Follow-up TODOs: ratification date remains unknown
-->

# Bonplein Constitution

Cette constitution fixe les règles permanentes du projet. Elle s'applique à tout le code nouveau.
Une dérogation est écrite, avec sa raison, dans le plan de la fonctionnalité concernée.

## Core Principles

### Stack

- Le code nouveau cible Dart 3.13 et Flutter 3.47.
- Les dépendances sont déclarées dans `pubspec.yaml` et chacune a un rôle distinct.
- Aucun secret, jeton, mot de passe ou clé privée n'est versionné.

### Architecture

- L'application suit une séparation MVVM entre l'interface, l'état de présentation et les données.
- Les nouvelles intégrations de données externes passent par un repository.
- Les modèles de données externes et les modèles métier restent distincts.
- Une page possède un ViewModel lorsqu'elle porte un état ou une logique métier ; ses widgets
  restent dédiés à l'affichage et aux interactions.

### Nommage

- Les noms du code, des fichiers et des répertoires sont en anglais ; les commentaires et la
  documentation sont en français.
- Les fichiers et répertoires utilisent `snake_case`, les variables, fonctions et propriétés
  utilisent `camelCase`, et les classes utilisent `PascalCase`.
- Un concept métier conserve le même nom anglais dans toutes les couches.

### Erreurs et données

- Les erreurs sont traitées explicitement ; aucun bloc de capture ne reste vide.
- Le refus ou l'indisponibilité de la géolocalisation constitue un état normal sans message
  d'erreur utilisateur.
- Une donnée de géocodage mal formée conserve à la fois un état technique et une information
  destinée à l'utilisateur.

### Tests

- Chaque test vérifie un comportement précis et porte un nom formulé comme ce comportement.
- Les règles métier des modèles, repositories et ViewModels disposent de tests unitaires.
- La suite de tests est exécutée avec `flutter test`.

## Propre au projet

- Les nouveaux widgets prennent leurs couleurs, tailles de texte et espacements dans le design
  system.
- Le développement et les releases passent par une pull request.
- La branche `dev` et la branche `main` ne reçoivent pas de push direct.
- Une release requiert la validation d'une autre personne.

## Workflow

- Toute modification de cette constitution est faite par un commit dont le message explique
  pourquoi.
- Chaque pull request vérifie la conformité du code nouveau à cette constitution.
- Les versions suivent le versionnage sémantique : une modification incompatible augmente la
  version majeure, une nouvelle règle augmente la version mineure, et une clarification augmente
  la version corrective.

## Governance

Cette constitution prévaut sur les pratiques contradictoires du projet. Toute dérogation est
documentée dans le plan de la fonctionnalité concernée avec sa raison. Les amendements sont
relus avec la pull request qui les introduit.

**Version** : 1.0.0 | **Ratifiée le** : TODO(RATIFICATION_DATE): date inconnue | **Dernier
amendement** : 2026-11-20
