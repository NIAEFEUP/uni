import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uni/model/providers/riverpod/profile_provider.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';

class RefreshState extends ConsumerWidget {
  const RefreshState({
    required this.onRefresh,
    required this.header,
    required this.body,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget? header;
  final Widget body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        ?header,
        Expanded(
          child: LayoutBuilder(
            builder: (context, viewportConstraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: RefreshIndicator(
                  key: GlobalKey<RefreshIndicatorState>(),
                  color: Theme.of(context).colorScheme.onSecondary,
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  notificationPredicate: (notification) =>
                      notification.metrics.axisDirection == AxisDirection.down,
                  onRefresh: () async {
                    await onRefresh();
                    if (context.mounted) {
                      await ProfileNotifier.fetchOrGetCachedProfilePicture(
                        ref.read(sessionProvider).value!,
                      );
                    }
                  },
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: viewportConstraints.maxHeight,
                      maxHeight: viewportConstraints.maxHeight,
                    ),
                    child: Builder(
                      builder: (context) => GestureDetector(
                        onHorizontalDragEnd: (dragDetails) {
                          if (dragDetails.primaryVelocity! > 2) {
                            Scaffold.of(context).openDrawer();
                          }
                        },
                        child: body,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
