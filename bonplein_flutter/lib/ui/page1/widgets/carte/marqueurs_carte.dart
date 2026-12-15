import 'package:bonplein_flutter/ui/core/themes/app_colors.dart';
import 'package:bonplein_flutter/ui/page1/view_models/carte_view_model.dart';
import 'package:flutter/material.dart';

Color couleurPrix(PriceLevel? niveau) => switch (niveau) {
  PriceLevel.bas => AppColors.vert,
  PriceLevel.moyen => AppColors.orange,
  PriceLevel.eleve => AppColors.rouge,
  null => AppColors.neutral400,
};

const _ombre = BoxShadow(
  color: Color(0x33000000),
  blurRadius: 4,
  offset: Offset(0, 2),
);

/// Pastille ronde avec une pompe centrée sur la station et colorée selon
/// son prix
class StationMarker extends StatelessWidget {
  const StationMarker({required this.niveau, this.tailleIcone = 20, super.key});

  final PriceLevel? niveau;
  final double tailleIcone;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: couleurPrix(niveau),
        shape: BoxShape.circle,
        border: const Border.fromBorderSide(
          BorderSide(color: AppColors.blanc, width: 2),
        ),
        boxShadow: const [_ombre],
      ),
      child: Icon(
        Icons.local_gas_station,
        color: AppColors.blanc,
        size: tailleIcone,
      ),
    );
  }
}

/// Grande pastille avec un contour doré pour la station la moins chère de la
/// zone affichée
class MoinsChereMarker extends StatelessWidget {
  const MoinsChereMarker({required this.niveau, super.key});

  static const taille = 60.0;

  final PriceLevel? niveau;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        color: AppColors.dore,
        shape: BoxShape.circle,
        boxShadow: [_ombre],
      ),
      child: StationMarker(niveau: niveau, tailleIcone: 28),
    );
  }
}

/// Regroupe des pastilles proches avec la couleur de la moins chère
class ClusterBulle extends StatelessWidget {
  const ClusterBulle({required this.nombre, required this.niveau, super.key});

  final int nombre;
  final PriceLevel? niveau;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: couleurPrix(niveau),
        shape: BoxShape.circle,
        border: const Border.fromBorderSide(
          BorderSide(color: AppColors.blanc, width: 2),
        ),
        boxShadow: const [_ombre],
      ),
      child: Text(
        '$nombre',
        style: const TextStyle(
          color: AppColors.blanc,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
