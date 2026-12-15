import 'package:bonplein_flutter/ui/core/themes/secondary_button_style.dart';
import 'package:flutter/material.dart';

/// Taille commune aux boutons posés sur la carte (FloatingActionButton.small)
const double tailleBoutonCarte = 40;

class RecenterButton extends StatelessWidget {
  const RecenterButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.bottomRight,
      // Sous la boussole : 10 de marge, le bouton, puis 12 d'écart
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 62, 10, 10),
        child: FloatingActionButton.small(
          heroTag: null,
          backgroundColor: SecondaryButtonStyle.fond(scheme),
          foregroundColor: SecondaryButtonStyle.icone(scheme),
          elevation: SecondaryButtonStyle.elevationCarte,
          shape: const CircleBorder(),
          tooltip: 'Recentrer',
          onPressed: onPressed,
          child: const Icon(Icons.my_location),
        ),
      ),
    );
  }
}

class CompassIcon extends StatelessWidget {
  const CompassIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: SecondaryButtonStyle.fond(scheme),
      elevation: SecondaryButtonStyle.elevationCarte,
      shape: const CircleBorder(),
      child: SizedBox.square(
        dimension: tailleBoutonCarte,
        child: CustomPaint(
          painter: _CompassNeedlePainter(
            nord: scheme.error,
            sud: scheme.outline,
            centre: SecondaryButtonStyle.icone(scheme),
          ),
        ),
      ),
    );
  }
}

class _CompassNeedlePainter extends CustomPainter {
  const _CompassNeedlePainter({
    required this.nord,
    required this.sud,
    required this.centre,
  });

  final Color nord;
  final Color sud;
  final Color centre;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final length = size.height * 0.34;
    final halfWidth = size.width * 0.12;

    final pointeNord = Path()
      ..moveTo(center.dx, center.dy - length)
      ..lineTo(center.dx + halfWidth, center.dy)
      ..lineTo(center.dx - halfWidth, center.dy)
      ..close();
    final pointeSud = Path()
      ..moveTo(center.dx, center.dy + length)
      ..lineTo(center.dx + halfWidth, center.dy)
      ..lineTo(center.dx - halfWidth, center.dy)
      ..close();

    canvas
      ..drawPath(pointeNord, Paint()..color = nord)
      ..drawPath(pointeSud, Paint()..color = sud)
      ..drawCircle(center, 2.5, Paint()..color = centre);
  }

  @override
  bool shouldRepaint(_CompassNeedlePainter oldDelegate) =>
      nord != oldDelegate.nord ||
      sud != oldDelegate.sud ||
      centre != oldDelegate.centre;
}
