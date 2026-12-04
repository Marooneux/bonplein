# Export — Recherche de station par nom

## Spécification

**Branche** : `001-station-search`  
**Créée le** : 2026-11-20  
**Statut** : Draft

### Description

L'utilisateur peut trouver une station en cherchant le nom de celle-ci afin de se renseigner dessus pour voir les prix des carburants.

## Scénarios utilisateur

### Rechercher une station par son nom — Priorité P1

En tant qu'utilisateur, je veux saisir le nom d'une station afin de la retrouver rapidement et consulter les informations qui lui sont associées.

**Test indépendant** : saisir le nom d'une station connue et vérifier que les stations correspondantes sont proposées.

**Scénarios d'acceptation** :

1. Étant donné que l'utilisateur se trouve sur l'écran de recherche, lorsqu'il saisit au moins trois caractères du nom d'une station, les stations correspondantes sont affichées.
2. Lorsque plusieurs stations correspondent à la saisie, chaque résultat est identifiable par son nom et son adresse.
3. Lorsqu'aucune station ne correspond, un message l'indique et propose de modifier la recherche.

### Consulter les prix des carburants — Priorité P1

En tant qu'utilisateur, je veux sélectionner une station trouvée afin de consulter ses prix de carburants.

**Test indépendant** : sélectionner un résultat de recherche et vérifier l'affichage des carburants et de leurs prix.

**Scénarios d'acceptation** :

1. La page de détail affiche le nom, l'adresse et les prix disponibles par type de carburant.
2. Un carburant sans prix disponible est signalé comme indisponible, sans prix inventé.
3. Si les prix ne peuvent pas être récupérés, un message l'explique et permet de revenir aux résultats.

## Cas particuliers

- Une saisie vide ou composée uniquement d'espaces invite l'utilisateur à saisir un nom.
- La recherche ignore les majuscules/minuscules et les espaces superflus aux extrémités.
- Deux stations portant le même nom restent distinguables grâce à leur adresse.
- Tous les résultats restent parcourables lorsqu'ils dépassent la zone visible.
- En cas de connexion indisponible, un message permet de réessayer.

## Exigences fonctionnelles

- **FR-001** : fournir un champ de saisie du nom d'une station.
- **FR-002** : rechercher à partir d'au moins trois caractères significatifs.
- **FR-003** : ignorer la casse et les espaces superflus aux extrémités.
- **FR-004** : afficher au minimum le nom et l'adresse des stations correspondantes.
- **FR-005** : indiquer clairement l'absence de résultat.
- **FR-006** : permettre de sélectionner un résultat pour accéder au détail.
- **FR-007** : afficher dans le détail le nom, l'adresse et les prix disponibles par type de carburant.
- **FR-008** : distinguer un prix indisponible d'un prix égal à zéro.
- **FR-009** : informer l'utilisateur en cas d'échec et proposer de réessayer ou de revenir.
- **FR-010** : permettre de revenir aux résultats sans perdre la saisie.

## Entités principales

- **Station** : point de vente identifié par un nom et une adresse.
- **Prix de carburant** : valeur associée à un type de carburant, avec son état de disponibilité et sa date de mise à jour lorsqu'elle est connue.
- **Recherche de station** : saisie de l'utilisateur et ensemble des stations correspondantes.

## Critères de succès

- **SC-001** : au moins 95 % des recherches valides affichent un résultat ou un état « aucun résultat » en moins de 3 secondes dans des conditions réseau normales.
- **SC-002** : au moins 90 % des utilisateurs de test trouvent une station connue en une tentative.
- **SC-003** : au moins 95 % des utilisateurs identifient le prix d'un carburant donné en moins de 30 secondes.
- **SC-004** : 100 % des prix indisponibles sont signalés sans valeur de remplacement présentée comme réelle.
- **SC-005** : 100 % des erreurs affichent un message compréhensible et une action permettant de poursuivre.

## Hypothèses

- L'écran de recherche est accessible sans authentification supplémentaire.
- Les données de stations et de prix proviennent d'une source existante et peuvent être temporairement indisponibles.
- La création ou la modification d'une station est hors périmètre.
- Les prix utilisent la devise fournie par les données disponibles.
- La recherche est destinée à un usage mobile avec clavier virtuel.

## Clarification en attente

**Question :** La recherche doit-elle trouver une station lorsque le texte saisi ne constitue qu’une partie de son nom ?

**Recommandation :** correspondance partielle, sans distinction majuscules/minuscules, avec la saisie pouvant apparaître n'importe où dans le nom.

| Option | Description |
|--------|-------------|
| A | Correspondance partielle : la saisie peut apparaître n'importe où dans le nom |
| B | Correspondance exacte : le nom complet doit être saisi |
| C | Correspondance par début de nom uniquement |
| Réponse courte | Fournir une autre réponse en 5 mots maximum |
