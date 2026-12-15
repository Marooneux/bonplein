import 'dart:async';

import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/location_problem_snack_bar.dart';
import 'package:bonplein_flutter/ui/nearby_stations/nearby_stations_screen.dart';
import 'package:flutter/material.dart';

/// Barre de recherche d'adresse avec ses suggestions, sur la carte et en
/// haut de la liste des stations.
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
  /// elle. Les suggestions s'ouvrent sous la ligne entière.
  final List<Widget> actions;

  final bool ouvreLaListe;
  final EdgeInsetsGeometry padding;

  @override
  State<AddressSearchBar> createState() => _AddressSearchBarState();
}

class _AddressSearchBarState extends State<AddressSearchBar> {
  static const double _tailleIconeDebut = 48;

  late final TextEditingController _controller = TextEditingController(
    text: widget.texteInitial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSuggestionTap(AddressSuggestion suggestion) async {
    _controller.text = suggestion.label;
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.viewModel.selectSuggestion(suggestion));
    if (widget.ouvreLaListe) await _ouvrirListe();
  }

  /// Stations autour de la position GPS (#229)
  Future<void> _onMaPosition() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final trouvee = await widget.viewModel.useCurrentLocation();
    if (!mounted) return;
    if (trouvee) {
      _controller.text = 'Ma position';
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
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _barre()),
              if (widget.actions.isNotEmpty) ...[
                // Avec les 4 px de marge des IconButton : 8 px visibles
                const SizedBox(width: 4),
                ...widget.actions,
              ],
            ],
          ),
          ListenableBuilder(
            listenable: widget.viewModel,
            builder: (context, _) {
              final suggestions = widget.viewModel.suggestions;
              if (suggestions.isEmpty) return const SizedBox.shrink();
              return Card(
                margin: const EdgeInsets.only(top: 4),
                clipBehavior: Clip.antiAlias,
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: suggestions.length,
                  itemBuilder: (context, index) {
                    final suggestion = suggestions[index];
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.place_outlined),
                      title: Text(suggestion.label),
                      onTap: () => _onSuggestionTap(suggestion),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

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
      onChanged: widget.viewModel.searchAddress,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    );
  }
}
