import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/generated/l10n/l10n.dart';
import 'package:uni/model/providers/riverpod/faculty_services_provider.dart';
import 'package:uni/view/faculty/widgets/generic_service_card.dart';
import 'package:uni/view/locale_notifier.dart';
import 'package:uni_ui/icons.dart';

class AllServiceCards extends ConsumerStatefulWidget {
  const AllServiceCards({super.key});

  @override
  ConsumerState<AllServiceCards> createState() => AllServiceCardsState();
}

class AllServiceCardsState extends ConsumerState<AllServiceCards> {
  late bool isGrid;

  @override
  void initState() {
    super.initState();
    isGrid = PreferencesController.getServiceCardsIsGrid();
  }

  void changeCardsToGrid() {
    setState(() {
      PreferencesController.setServiceCardsIsGrid(true);
      isGrid = true;
    });
  }

  void changeCardsToList() {
    setState(() {
      PreferencesController.setServiceCardsIsGrid(false);
      isGrid = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final languageCode = ref.watch(localeProvider).localeCode.languageCode;
    String dayName(int weekday) {
      final name = DateFormat.E(
        languageCode,
      ).format(DateTime(2024, 1, weekday));
      return name[0].toUpperCase() + name.substring(1);
    }

    final niddleServices = ref
        .watch(facultyServicesProvider(ServicesQuery.feup))
        .value;
    final services = niddleServices != null && niddleServices.isNotEmpty
        ? niddleServices
              .map(
                (service) => ServicesCard(
                  name: service.name,
                  openingHours: service
                      .openingHoursOn(DateTime.now().weekday)
                      .take(2)
                      .toList(),
                  modalSchedule: service.weeklySchedule(dayName),
                  location: service.location,
                  telephone: service.phoneNumber,
                  email: service.email,
                ),
              )
              .toList()
        : <Widget>[
            ServicesCard(
              name: S.of(context).library,
              openingHours: const ['8:30h - 19:30h'],
              location: S.of(context).library_building,
              telephone: '+351 225 081 442',
              email: 'biblioteca@fe.up.pt',
            ),
            ServicesCard(
              name: S.of(context).goi,
              openingHours: const ['9:30h - 15:30h'],
              location: 'A210, A211a, A211b, A212, A276',
              telephone: '+351 220 413 578',
              email: 'spo@fe.up.pt',
            ),
            ServicesCard(
              name: 'FEUP ${S.of(context).copy_center}',
              openingHours: const ['9:00h - 11:30h', '12:30h - 18:00h'],
              location: S.of(context).copy_center_building.split(' | ')[0],
              telephone: '+351 220 994 122',
            ),
            ServicesCard(
              name: 'AEFEUP ${S.of(context).copy_center}',
              openingHours: const ['9:00h - 11:30h', '12:30h - 18:00h'],
              location: S.of(context).copy_center_building.split(' | ')[1],
              telephone: '+351 220 994 132',
              email: 'editorial@aefeup.pt',
            ),
            ServicesCard(
              name: S.of(context).dona_bia,
              openingHours: const ['9:00h - 12:00h', '14:00h - 18:00h'],
              location: S.of(context).dona_bia_building,
              telephone: '+351 225 081 416',
              email: 'papelaria.fe.up@gmail.com',
            ),
            const ServicesCard(
              name: 'Infodesk',
              openingHours: ['9:30h - 13:00h', '14:00h - 17:30h'],
              location: 'FEUP Entrance',
              telephone: '+351 225 081 400',
              email: 'infodesk@fe.up.pt',
            ),
            ServicesCard(
              name: S.of(context).multimedia_center,
              openingHours: const ['9:00h - 12:30h', '14:30h - 17:00h'],
              location: '${S.of(context).room} B123',
              telephone: '+351 225 081 466',
              email: 'imprimir@fe.up.pt',
            ),
            ServicesCard(
              name: S.of(context).academic_services,
              openingHours: const ['11:00h - 16:00h'],
              telephone: '+351 225 081 977',
            ),
          ];

    return Column(
      children: [
        Row(
          children: [
            Text(
              S.of(context).services,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const Spacer(),
            IconButton(
              onPressed: changeCardsToList,
              icon: UniIcon(
                UniIcons.list,
                color: Theme.of(context).colorScheme.onSecondary,
              ),
            ),
            IconButton(
              onPressed: changeCardsToGrid,
              icon: UniIcon(
                UniIcons.grid,
                color: Theme.of(context).colorScheme.onSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        GridView.count(
          crossAxisCount: isGrid ? 2 : 1,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          childAspectRatio: isGrid
              ? (width - 40) / (width * 3.25) * 5
              : (width - 32) / width * 3.25,
          // Calculate aspect ratio, to avoid inconsistencies between grid and list view
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: services,
        ),
      ],
    );
  }
}
