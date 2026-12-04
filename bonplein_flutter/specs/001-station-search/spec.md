# Feature Specification: Recherche de station par nom

**Feature Branch**: `001-station-search`

**Created**: 2026-11-20

**Status**: Draft

**Input**: User description: "L'utilisateur peut trouver une station en cherchant le nom de celle-ci afin de se renseigner dessus pour voir les prix des carburants"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Rechercher une station par son nom (Priority: P1)

En tant qu'utilisateur, je veux saisir le nom d'une station afin de la retrouver rapidement et consulter les informations qui lui sont associées.

**Why this priority**: La recherche est le parcours principal qui donne accès aux informations sur les prix des carburants.

**Independent Test**: Peut être testé en saisissant le nom d'une station connue et en vérifiant que les stations correspondantes sont proposées.

**Acceptance Scenarios**:

1. **Given** que l'utilisateur se trouve sur l'écran de recherche, **When** il saisit au moins trois caractères du nom d'une station, **Then** les stations correspondant à sa saisie sont affichées.
2. **Given** que plusieurs stations correspondent à la saisie, **When** l'utilisateur consulte les résultats, **Then** chaque résultat est identifiable par son nom et son adresse.
3. **Given** que la saisie ne correspond à aucune station, **When** la recherche est effectuée, **Then** un message indique qu'aucune station n'a été trouvée et propose de modifier la recherche.

### User Story 2 - Consulter les prix des carburants (Priority: P1)

En tant qu'utilisateur, je veux sélectionner une station trouvée afin de consulter ses prix de carburants.

**Why this priority**: L'accès aux prix est la valeur recherchée par l'utilisateur lorsqu'il cherche une station.

**Independent Test**: Peut être testé en sélectionnant un résultat de recherche et en vérifiant l'affichage des carburants et de leurs prix.

**Acceptance Scenarios**:

1. **Given** qu'une liste de résultats est affichée, **When** l'utilisateur sélectionne une station, **Then** la page de détail affiche le nom et l'adresse de la station ainsi que les prix disponibles par type de carburant.
2. **Given** qu'un prix de carburant n'est pas disponible pour la station sélectionnée, **When** l'utilisateur consulte le détail, **Then** ce carburant est signalé comme indisponible plutôt que présenté avec un prix inventé.
3. **Given** que les données de prix ne peuvent pas être récupérées, **When** l'utilisateur ouvre le détail d'une station, **Then** un message explicite l'indisponibilité des prix et permet de revenir aux résultats.

### Edge Cases

- Une saisie vide ou composée uniquement d'espaces ne déclenche pas de recherche et invite l'utilisateur à saisir un nom.
- La recherche ne fait pas de différence entre les majuscules et les minuscules et tolère les espaces superflus au début ou à la fin.
- Une station portant un nom identique à une autre reste distinguable grâce à son adresse.
- Si plusieurs résultats dépassent la zone visible, l'utilisateur peut parcourir l'ensemble des résultats.
- Si la connexion est indisponible pendant la recherche, un message explique que les résultats ne peuvent pas être chargés et permet de réessayer.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Le système DOIT fournir un champ permettant de saisir le nom d'une station.
- **FR-002**: Le système DOIT rechercher des stations à partir d'une saisie contenant au moins trois caractères significatifs.
- **FR-003**: Le système DOIT ignorer la différence entre les majuscules et les minuscules ainsi que les espaces superflus aux extrémités de la saisie.
- **FR-004**: Le système DOIT afficher les stations correspondant à la recherche avec, au minimum, leur nom et leur adresse.
- **FR-005**: Le système DOIT indiquer clairement lorsqu'aucune station ne correspond à la recherche.
- **FR-006**: L'utilisateur DOIT pouvoir sélectionner un résultat pour accéder au détail de la station.
- **FR-007**: Le détail d'une station DOIT afficher son nom, son adresse et les prix disponibles pour chaque type de carburant.
- **FR-008**: Le système DOIT distinguer un prix indisponible d'un prix égal à zéro et ne DOIT jamais afficher une valeur inventée.
- **FR-009**: Le système DOIT informer l'utilisateur lorsque la recherche ou le chargement des prix échoue et proposer une action de réessai ou de retour.
- **FR-010**: Le système DOIT permettre à l'utilisateur de revenir de la page de détail vers les résultats de recherche sans perdre sa saisie.

### Key Entities

- **Station**: Point de vente de carburant identifié par un nom, une adresse et les informations nécessaires pour le distinguer d'autres stations.
- **Prix de carburant**: Valeur associée à un type de carburant dans une station, avec son état de disponibilité et la date de mise à jour lorsqu'elle est connue.
- **Recherche de station**: Saisie de l'utilisateur et ensemble ordonné des stations correspondantes.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Au moins 95 % des recherches valides affichent un résultat ou un état « aucun résultat » en moins de 3 secondes dans des conditions réseau normales.
- **SC-002**: Au moins 90 % des utilisateurs de test trouvent une station connue en une seule tentative de recherche.
- **SC-003**: Au moins 95 % des utilisateurs de test qui sélectionnent une station identifient le prix d'un carburant donné en moins de 30 secondes.
- **SC-004**: 100 % des prix indisponibles sont signalés comme tels, sans valeur de remplacement présentée comme un prix réel.
- **SC-005**: 100 % des erreurs de recherche ou de chargement des prix donnent lieu à un message compréhensible et à une action permettant de poursuivre le parcours.

## Assumptions

- Les utilisateurs peuvent accéder à l'écran de recherche sans étape d'authentification supplémentaire.
- Les données de stations et de prix sont fournies par une source existante et peuvent être temporairement indisponibles.
- La recherche par nom est limitée aux stations connues de cette source ; la création ou la modification d'une station est hors périmètre.
- Les prix sont affichés dans la devise utilisée par les données disponibles, avec leur date de mise à jour lorsqu'elle est fournie.
- La recherche est destinée à un usage mobile et doit rester utilisable avec un clavier virtuel.
