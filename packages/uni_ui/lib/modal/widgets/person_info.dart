import 'package:material_ui/material_ui.dart';

class ModalPersonInfo extends StatelessWidget {
  const ModalPersonInfo({this.image, required this.name});

  final Image? image;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.0),
      child: Column(
        children: [
          CircleAvatar(
            radius: 60.0,
            backgroundImage: image?.image,
            backgroundColor: Theme.of(context).colorScheme.onSecondary,
          ),
          Padding(padding: EdgeInsets.only(top: 10.0)),
          Text(
            name,
            style: Theme.of(context).textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
