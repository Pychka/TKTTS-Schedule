import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/get_screen_radii.dart';
import 'package:tktts_schedule/screens/additional/schedule_share_screen.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/theme_context_ext.dart';
import 'package:tktts_schedule/themes/light_blue.dart';

IconButton shareButton(
  BuildContext context,
  {
    DateTime? from,
    bool singleDay = false,
    Color? backgroundColor,
    Color? fontColor,
    Color? highlightColor,
    ButtonStyle? style,
    BorderRadius? radius
  }){
  final theme = Theme.of(context);
  radius ??= BorderRadius.circular(20);
  style ??= IconButton.styleFrom(
    backgroundColor: AppPalette.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: radius,
    ),
  );

  return IconButton(
    style: style,
    tooltip: context.l10n.shareSchedule,
    onPressed: () {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) {
          final currentModel = SessionInfo.instance.scheduleService.currentModel?.object;
          if(currentModel == null) return SizedBox.shrink();

          return Dialog(
            backgroundColor: theme.colorScheme.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  Padding(padding: EdgeInsetsGeometry.only(left: 7.5, right: 7.5, top: 7.5),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsetsGeometry.only(left: 7.5),
                            child: Text(
                              context.l10n.share,
                              style: theme.textTheme.headlineMedium,
                            ),
                          )
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close,
                            size: 25
                          ),
                          style: IconButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size.square(40),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            backgroundColor: Color(0x40000000),
                            shape: RoundedRectangleBorder(
                              borderRadius: getAdjustedRadius(radius!, -5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(
                    color: theme.colorScheme.onSurfaceVariant,
                    thickness: 0.5,
                    height: 1.5,
                  ),
                  Padding(padding: EdgeInsetsGeometry.fromLTRB(10, 0, 10, 10),
                    child: ScheduleSchareScreen(
                      baseModel: currentModel,
                      from: from,
                      singleDay: singleDay,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
    icon: Icon(
      Icons.ios_share_outlined,
      color: fontColor,
      size: 28
    )
  );
}