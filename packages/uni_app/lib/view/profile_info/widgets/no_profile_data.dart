import 'package:material_ui/material_ui.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/view/widgets/expanded_image_label.dart';

class NoProfileDataWidget extends StatelessWidget {
  const NoProfileDataWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ImageLabel(
      imagePath: 'assets/images/personal_info.png',
      label: S.of(context).no_info,
      labelTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 18,
        color: Theme.of(context).colorScheme.primary,
      ),
      sublabel: S.of(context).no_info_description,
      sublabelTextStyle: Theme.of(context).textTheme.bodyLarge,
    );
  }
}
