import 'package:material_ui/material_ui.dart';
import 'package:uni_ui/common/generic_squircle.dart';

class GenericCard extends StatelessWidget {
  const GenericCard({
    super.key,
    this.margin,
    this.padding,
    this.color,
    this.shadowColor,
    this.borderRadius,
    this.blurRadius,
    this.onClick,
    this.child,
    this.gradient,
    required this.tooltip,
  });

  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? shadowColor;
  final double? borderRadius;
  final double? blurRadius;
  final VoidCallback? onClick;
  final Widget? child;
  final Gradient? gradient;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: tooltip,
      child: Container(
        margin: margin ?? const EdgeInsets.all(4),
        decoration: ShapeDecoration(
          shadows: [
            BoxShadow(
              color: shadowColor ?? theme.colorScheme.shadow,
              blurRadius: blurRadius ?? 0,
            ),
          ],
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 20),
          ),
        ),
        child: GestureDetector(
          onTap: onClick,
          child: GenericSquircle(
            borderRadius: borderRadius,
            child: Container(
              decoration: BoxDecoration(
                color: color ?? theme.colorScheme.secondary,
                gradient: gradient,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Padding(
                  padding: padding ?? const EdgeInsets.all(10),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
