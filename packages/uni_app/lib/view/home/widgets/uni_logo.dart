import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

class UniLogo extends StatelessWidget {
  const UniLogo({super.key, this.iconColor});

  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return ButtonTheme(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: const RoundedRectangleBorder(),
      child: SvgPicture.asset(
        colorFilter: ColorFilter.mode(
          iconColor ?? Theme.of(context).primaryColor,
          BlendMode.srcIn,
        ),
        'assets/images/logo_dark.svg',
        height: 35,
      ),
    );
  }
}
