import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uni/generated/l10n.dart';

class FLoginButton extends StatelessWidget {
  const FLoginButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.all(18),
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: const Color(0xFFFFF5F3),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SvgPicture.asset('assets/images/AAI.svg', height: 24),
          const SizedBox(width: 16),
          Text(
            S.of(context).login,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: const Color(0xFF0F0607)),
            textAlign: TextAlign.left,
          ),
        ],
      ),
    );
  }
}
