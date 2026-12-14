import 'dart:async';

import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:flutter/material.dart';

/// Explique pourquoi le GPS est inaccessible et propose les réglages (#230)
void showLocationProblem(BuildContext context, SearchViewModel viewModel) {
  final probleme = viewModel.locationProblem;
  final message = switch (probleme) {
    LocationProblem.servicesDisabled =>
      'Activez la localisation pour voir les stations autour de vous.',
    LocationProblem.denied || LocationProblem.deniedForever =>
      'Autorisez BonPlein à accéder à votre position dans les réglages.',
    LocationProblem.unavailable ||
    null => 'Position introuvable pour le moment, réessayez.',
  };
  final reglages = probleme != null && probleme != LocationProblem.unavailable;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: reglages
            ? SnackBarAction(
                label: 'Réglages',
                onPressed: () => unawaited(viewModel.openLocationSettings()),
              )
            : null,
      ),
    );
}
