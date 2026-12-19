import 'package:material_ui/material_ui.dart'; // Проверь свой импорт material_ui
import 'package:tktts_schedule/theme_context_ext.dart';
import 'package:tktts_schedule/ui_models/lessons_model.dart';

class LessonCard extends StatefulWidget {
  final LessonsModel lesson;
  final bool isCurrent;
  final double width;
  final TextScaler scaler;
  final Widget Function(LessonsModel, bool) footerBuilder;
  final bool showAdditionalInfo;
  final BorderRadius radius;

  const LessonCard({
    super.key,
    required this.lesson,
    required this.isCurrent,
    required this.width,
    required this.scaler,
    required this.footerBuilder,
    required this.radius,
    this.showAdditionalInfo = true,
  });

  @override
  State<LessonCard> createState() => _LessonCardState();
}

class _LessonCardState extends State<LessonCard> {
  bool _isSelected = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isHighlighted = (widget.isCurrent || _isSelected) && widget.showAdditionalInfo;
    final textColor = isHighlighted ? colors.onPrimary : null;
    return SizedBox(
      width: widget.width,
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: widget.radius),
        clipBehavior: Clip.antiAlias,
        color: isHighlighted ? colors.primary : Colors.transparent,
        child: MergeSemantics(
          child: InkWell(
            onTapDown: (details) {
              setState(() {
                _isSelected = true;
              });
            },
            onTapUp: (details) {
              setState(() {
                _isSelected = false;
              });
            },
            
            splashColor: Colors.transparent,
            highlightColor: colors.primary,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                spacing: 10,
                children: [
                  Row(
                    spacing: 30,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          spacing: 5,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  context.l10n.lessonNumber(widget.lesson.call.time),
                                  textScaler: widget.scaler,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: textColor,
                                  ),
                                ),
                                Text(
                                  "${widget.lesson.call.timeStart} - ${widget.lesson.call.timeEnd}",
                                  textScaler: widget.scaler,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              widget.lesson.couple.subject,
                              textScaler: widget.scaler,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: textColor,
                              ),
                            ),
                            widget.footerBuilder(widget.lesson, widget.isCurrent || _isSelected),
                          ],
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        )
      ),
    );
  }
}
