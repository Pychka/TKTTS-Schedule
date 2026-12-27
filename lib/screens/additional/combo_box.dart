import 'dart:ui';
import 'package:collection/collection.dart';
import 'package:http/retry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/combo_box_item.dart';
import 'package:tktts_schedule/screens/additional/glass_container.dart';
import 'package:tktts_schedule/theme_context_ext.dart';

class ComboBox<T> extends StatefulWidget {
  final T initialValue;
  final List<ComboBoxItem<T>> values;
  final double fontSize;
  final TextScaler? textScaler;
  final BorderRadius borderRadius;
  final ValueChanged<T> onChanged;
  final Color? baseColor;
  final String? baseText;
  final IconData? baseIcon;

  const ComboBox({
    super.key,
    required this.initialValue,
    required this.values,
    required this.onChanged,
    required this.borderRadius,
    this.fontSize = 16,
    this.textScaler,
    this.baseText,
    this.baseIcon,
    this.baseColor
  });

  @override
  State<ComboBox<T>> createState() => _ComboBoxState<T>();
}

class _ComboBoxState<T> extends State<ComboBox<T>> {
  late T selectedValue;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    selectedValue = widget.values.any((x) => x.value == widget.initialValue)
        ? widget.initialValue
        : widget.values.first.value;
  }

  @override
  void didUpdateWidget(covariant ComboBox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.values.isNotEmpty && !widget.values.contains(selectedValue)) {
      selectedValue = widget.values.any((x) => x.value == widget.initialValue)
          ? widget.initialValue
          : widget.values.first.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textScaler = widget.textScaler ?? TextScaler.linear(1);
    return PopupMenuButton<T>(
      tooltip: widget.baseText,
      menuPadding: EdgeInsets.zero,
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      initialValue: widget.initialValue,
      onSelected: (val) {
        selectedValue = val;
        widget.onChanged(val);
      },
      constraints: const BoxConstraints(
        maxHeight: 250
      ),
      borderRadius: widget.borderRadius,
      shape: RoundedRectangleBorder(borderRadius: widget.borderRadius),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: widget.borderRadius,
        ),
        child: Row(
          spacing: 5,
          mainAxisSize: MainAxisSize.min,
          children: [
            if(widget.baseIcon != null)
              Icon(
                widget.baseIcon,
                color: colors.onPrimary,
                size: textScaler.scale(24)
              ),
            if(widget.baseText != null)
              Text(
                widget.baseText!,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.onPrimary
                ),
                textScaler: textScaler,
              ),
          ],
        ),
      ),
      itemBuilder: (BuildContext popupContext) => [
        PopupMenuItem<T>(
          enabled: false,
          padding: EdgeInsets.zero,
          child: GlassContainer(
            borderRadius: widget.borderRadius,
            blurSigma: 4.5,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Text(
                    widget.baseText ?? '',
                    style: TextStyle(
                      fontSize: textScaler.scale(18),
                      fontWeight: FontWeight.w900,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
                Divider(
                  height: 1.5,
                  thickness: 0.75,
                  color: colors.onPrimary
                ),
                ...widget.values.mapIndexed(
                  (index, item) {
                    return _buildGlassMenuItem(
                      popupContext,
                      item.value,
                      item.name,
                      textScaler,
                      item.value == selectedValue,
                      isLast: index == widget.values.length - 1
                    );
                  },
                )
              ]
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassMenuItem(
    BuildContext popupContext,
    T value,
    String title,
    TextScaler scaler,
    bool isSelected,
    {
      bool isLast = false,
      BorderRadius? radius,
    }) {
    final buttonRadius = isLast
      ? radius ?? BorderRadius.circular(0)
      : BorderRadius.zero;
    final theme = Theme.of(popupContext);
    final colors = theme.colorScheme;
    return InkWell(
      onTap: () {
        Navigator.pop(popupContext, value);
      },
      mouseCursor: SystemMouseCursors.click,
      borderRadius: buttonRadius,
      child: Container(
        width: double.infinity,
        color:  isSelected ? colors.primary : Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          title,
          textScaler: scaler,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
            color: colors.onPrimary
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
