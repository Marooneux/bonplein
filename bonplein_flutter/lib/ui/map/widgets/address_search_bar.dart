import 'dart:async';

import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/location_problem_snack_bar.dart';
import 'package:bonplein_flutter/ui/nearby_stations/nearby_stations_screen.dart';
import 'package:flutter/material.dart';

/// Barre de recherche d'adresse, sur la carte et en haut de la liste des
/// stations. C'est un [SearchAnchor] Material 3 : un appui ouvre la vue de
/// recherche par-dessus la page (plein écran sur téléphone), les suggestions
/// ne poussent donc pas le reste de la page.
///
/// Sur la carte ([ouvreLaListe] vrai) choisir une adresse ouvre la liste des
/// stations. Sur la liste, elle est rechargée sur place.
class AddressSearchBar extends StatefulWidget {
  const AddressSearchBar({
    required this.viewModel,
    required this.hintText,
    this.onRetour,
    this.leading,
    this.trailing,
    this.texteInitial,
    this.actions = const [],
    this.ouvreLaListe = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    super.key,
  });

  final SearchViewModel viewModel;
  final String hintText;
  // Appelée au retour de la page de liste
  final VoidCallback? onRetour;

  /// Icône de début, la loupe par défaut
  final Widget? leading;

  /// Boutons de fin, le bouton « Ma position » par défaut
  final List<Widget>? trailing;

  /// Texte déjà écrit dans la barre, par exemple l'adresse choisie
  final String? texteInitial;

  /// Boutons placés à droite de la barre, sur la même ligne et centrés sur
  /// elle
  final List<Widget> actions;

  final bool ouvreLaListe;
  final EdgeInsetsGeometry padding;

  @override
  State<AddressSearchBar> createState() => _AddressSearchBarState();
}

class _AddressSearchBarState extends State<AddressSearchBar> {
  static const double _tailleIconeDebut = 48;
  static const _maPosition = 'Ma position';

  late final SearchController _controller = SearchController()
    ..text = widget.texteInitial ?? '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSuggestionTap(AddressSuggestion suggestion) async {
    // Ferme la vue de recherche en laissant l'adresse dans la barre
    _controller.closeView(suggestion.label);
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.viewModel.selectSuggestion(suggestion));
    if (widget.ouvreLaListe) await _ouvrirListe();
  }

  /// Stations autour de la position GPS (#229)
  Future<void> _onMaPosition() async {
    if (_controller.isOpen) _controller.closeView(null);
    FocusManager.instance.primaryFocus?.unfocus();
    final trouvee = await widget.viewModel.useCurrentLocation();
    if (!mounted) return;
    if (trouvee) {
      _controller.text = _maPosition;
      if (widget.ouvreLaListe) await _ouvrirListe();
    } else {
      showLocationProblem(context, widget.viewModel);
    }
  }

  /// Ouvre la liste des stations et remet la recherche à zéro au retour
  Future<void> _ouvrirListe() async {
    // Se termine quand on revient sur l'accueil (retour ou onglet Carte).
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NearbyStationsScreen(viewModel: widget.viewModel),
      ),
    );
    if (!mounted) return;
    _controller.clear();
    widget.viewModel
      ..searchAddress('')
      ..reinitialiserPosition();
    widget.onRetour?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.padding,
      child: Row(
        children: [
          Expanded(
            child: SearchAnchor(
              searchController: _controller,
              viewHintText: widget.hintText,
              // Les suggestions arrivent du view model après 400 ms sans frappe
              viewOnChanged: widget.viewModel.searchAddress,
              builder: (context, controller) => _barre(),
              suggestionsBuilder: (context, controller) => [
                _MaPositionTile(onTap: _onMaPosition),
                ListenableBuilder(
                  listenable: widget.viewModel,
                  builder: (context, _) => Column(
                    children: [
                      for (final suggestion in widget.viewModel.suggestions)
                        ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(suggestion.label),
                          onTap: () => _onSuggestionTap(suggestion),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (widget.actions.isNotEmpty) ...[
            // Avec les 4 px de marge des IconButton : 8 px visibles
            const SizedBox(width: 4),
            ...widget.actions,
          ],
        ],
      ),
    );
  }

  /// La barre fermée : on la touche pour ouvrir la vue de recherche
  Widget _barre() {
    return SearchBar(
      controller: _controller,
      hintText: widget.hintText,
      // Emplacement fixe de 48 px, la taille d'un IconButton : la loupe de
      // la carte et la flèche retour de la liste sont au même endroit
      leading: SizedBox.square(
        dimension: _tailleIconeDebut,
        child: Center(child: widget.leading ?? const Icon(Icons.search)),
      ),
      trailing:
          widget.trailing ??
          [
            ListenableBuilder(
              listenable: widget.viewModel,
              builder: (context, _) => widget.viewModel.isLocating
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    )
                  : IconButton(
                      tooltip: 'Stations autour de moi',
                      icon: const Icon(Icons.my_location),
                      onPressed: _onMaPosition,
                    ),
            ),
          ],
      onTap: () {
        // Les suggestions partent de l'adresse déjà écrite
        final texte = _controller.text;
        if (texte != _maPosition) widget.viewModel.searchAddress(texte);
        _controller.openView();
      },
    );
  }
}

/// Première ligne de la vue de recherche : les stations autour de moi
class _MaPositionTile extends StatelessWidget {
  const _MaPositionTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.my_location),
      title: const Text(_AddressSearchBarState._maPosition),
      onTap: onTap,
    );
  }
}
