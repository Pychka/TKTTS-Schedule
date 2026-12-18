import 'dart:ui';
import 'package:material_ui/material_ui.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final Color borderColor;
  final double blurSigma;

  GlassContainer({
    super.key,
    required this.child,
    BorderRadius? borderRadius,
    this.borderColor = const Color(0x7CD3EAFF),
    this.blurSigma = 6.5,
  }) : borderRadius = borderRadius ?? BorderRadius.circular(15.0);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            borderRadius: borderRadius,
            border: Border.all(
              color: borderColor,
              width: 1,
            ),
          ),
          child: Material(
            type: MaterialType.transparency, 
            child: child,
          ),
        ),
      ),
    );
  }
}
