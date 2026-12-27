import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/get_size.dart';
import 'package:tktts_schedule/ui_models/settings_group.dart';

class SettingsScreen extends StatefulWidget{
  final List<SettingsGroup> groups;
  const SettingsScreen({
    required this.groups,
    super.key
  });

  @override
  State<StatefulWidget> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, constraints) {
      const horizontalPadding = 10.0;
      const spacing = 10.0;
      const baseItemWidth = 150.0;

      final maxAvailableWidth = constraints.maxWidth - horizontalPadding;

      int maxColsByScreen = ((maxAvailableWidth + spacing) / (baseItemWidth + spacing)).floor();
      if (maxColsByScreen < 1) maxColsByScreen = 1;

      final columns = maxColsByScreen.clamp(1, 3).clamp(1, widget.groups.length);

      final itemWidth = getSize(baseItemWidth, maxAvailableWidth, space: spacing, screenSpace: 0);

      final cardWidth = (itemWidth * columns) + (spacing * (columns - 1)) + horizontalPadding;

      return Padding(
        padding: const EdgeInsets.fromLTRB(0, 10, 0, 84),
        child: SizedBox(
          width: cardWidth,
          child: Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            color: colorScheme.surfaceContainer,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: List.generate(widget.groups.length, (index) {
                  final group = widget.groups[index];
                  return SizedBox(
                    width: itemWidth,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            spacing: 12,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                                child: Icon(
                                  group.icon,
                                  size: 30,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  group.titleBuilder(context),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (group.widgets.isNotEmpty) ...group.widgets,
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      );
    });
  }
}