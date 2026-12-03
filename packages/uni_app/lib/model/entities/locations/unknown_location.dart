import 'package:material_ui/material_ui.dart';
import 'package:uni/model/entities/location.dart';
import 'package:uni_ui/icons.dart';

class UnknownLocation implements Location {
  UnknownLocation(this.floor, this.type, {this.locationGroupId});
  @override
  final int floor;

  @override
  final weight = 4;

  @override
  final icon = UniIcons.questionMark;

  final int? locationGroupId;

  final String type;

  @override
  String description(BuildContext context) {
    return type;
  }

  @override
  String dedupKey() {
    return 'unknown|$floor|${type.trim().toLowerCase()}';
  }

  @override
  Map<String, dynamic> toMap({int? groupId}) {
    return {'floor': floor, 'type': type};
  }
}
