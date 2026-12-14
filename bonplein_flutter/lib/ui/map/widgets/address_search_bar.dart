import 'dart:async';

import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:bonplein_flutter/ui/nearby_stations/nearby_stations_screen.dart';
import 'package:flutter/material.dart';

class AddressSearchBar extends StatefulWidget {
  const AddressSearchBar({
    required this.viewModel,
    required this.hintText,
    this.onRetour,
    super.key,
  });

  final SearchViewModel viewModel;
  final String hintText;
  // Appelée au retour de la page de liste
  final VoidCallback? onRetour;

  @override
  State<AddressSearchBar> createState() => _AddressSearchBarState();
}

class _AddressSearchBarState extends State<AddressSearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSuggestionTap(AddressSuggestion suggestion) async {
    _controller.text = suggestion.label;
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.viewModel.selectSuggestion(suggestion));
    await _ouvrirListe();
  }

  /// Stations autour de la position GPS (#229)
  Future<void> _onMaPosition() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final trouvee = await widget.viewModel.useCurrentLocation();
    if (!mounted) return;
    if (trouvee) {
      _controller.text = 'Ma position';
      await _ouvrirListe();
    } else {
      _afficherProblemeGps();
    }
  }

  /// Explique pourquoi le GPS est inaccessible et propose les réglages (#230)
  void _afficherProblemeGps() {
    final probleme = widget.viewModel.locationProblem;
    final message = switch (probleme) {
      LocationProblem.servicesDisabled =>
        'Activez la localisation pour voir les stations autour de vous.',
      LocationProblem.denied || LocationProblem.deniedForever =>
        'Autorisez BonPlein à accéder à votre position dans les réglages.',
      LocationProblem.unavailable ||
      null => 'Position introuvable pour le moment, réessayez.',
    };
    final reglages =
        probleme != null && probleme != LocationProblem.unavailable;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: reglages
              ? SnackBarAction(
                  label: 'Réglages',
                  onPressed: () =>
                      unawaited(widget.viewModel.openLocationSettings()),
                )
              : null,
        ),
      );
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          SearchBar(
            controller: _controller,
            hintText: widget.hintText,
            leading: const Icon(Icons.search),
            trailing: [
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
}
