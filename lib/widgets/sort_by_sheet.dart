import 'package:material_ui/material_ui.dart';
import 'package:mornye/theme/app_tokens.dart';
import 'package:mornye/theme/mornye_theme.dart';
import 'package:mornye/widgets/app_bottom_sheet.dart';
import 'package:mornye/widgets/app_icon.dart';
import 'package:mornye/widgets/mornye_chrome.dart';
import 'package:mornye/widgets/settings_group.dart';

/// One sortable field: its label and the saved modes for each direction.
class SortByField {
  const SortByField({
    required this.label,
    required this.ascendingMode,
    required this.descendingMode,
  });

  final String label;
  final String ascendingMode;
  final String descendingMode;

  bool get hasDirection => ascendingMode != descendingMode;

  bool contains(String mode) => mode == ascendingMode || mode == descendingMode;
}

/// A "Sort by" sheet: the fields as a list, with one ASC/DESC switch for the
/// chosen field. [onChanged] fires as soon as the direction or a field is
/// picked, so the list behind the sheet re-sorts without waiting for a close.
Future<void> showSortBySheet({
  required BuildContext context,
  required String title,
  required List<SortByField> fields,
  required String currentMode,
  required ValueChanged<String> onChanged,
  bool useRootNavigator = false,
}) {
  return showAppModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: useRootNavigator,
    builder: (_) => _SortBySheet(
      title: title,
      fields: fields,
      currentMode: currentMode,
      onChanged: onChanged,
    ),
  );
}

class _SortBySheet extends StatefulWidget {
  const _SortBySheet({
    required this.title,
    required this.fields,
    required this.currentMode,
    required this.onChanged,
  });

  final String title;
  final List<SortByField> fields;
  final String currentMode;
  final ValueChanged<String> onChanged;

  @override
  State<_SortBySheet> createState() => _SortBySheetState();
}

class _SortBySheetState extends State<_SortBySheet> {
  late String _mode = widget.currentMode;
  late bool _ascending = _fieldFor(_mode)?.ascendingMode == _mode;

  SortByField? _fieldFor(String mode) {
    for (final field in widget.fields) {
      if (field.contains(mode)) return field;
    }
    return null;
  }

  void _setDirection(bool ascending) {
    final field = _fieldFor(_mode);
    if (field == null || !field.hasDirection) return;
    if (_ascending == ascending) return;
    setState(() {
      _ascending = ascending;
      _mode = ascending ? field.ascendingMode : field.descendingMode;
    });
    widget.onChanged(_mode);
  }

  void _chooseField(SortByField field) {
    final selected = _fieldFor(_mode);
    if (identical(selected, field)) {
      Navigator.of(context).pop();
      return;
    }
    final mode = field.hasDirection
        ? (_ascending ? field.ascendingMode : field.descendingMode)
        : field.ascendingMode;
    widget.onChanged(mode);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final field = _fieldFor(_mode);
    return AppBottomSheet(
      title: widget.title,
      maxHeightFactor: 0.85,
      titleTrailing: _SortDirectionToggle(
        ascending: _ascending,
        enabled: field?.hasDirection ?? false,
        onChanged: _setDirection,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in widget.fields)
              _SortByRow(
                label: option.label,
                selected: identical(field, option),
                onTap: () => _chooseField(option),
              ),
          ],
        ),
      ),
    );
  }
}

class _SortByRow extends StatelessWidget {
  const _SortByRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = context.isMornye ? 28.0 : context.tokens.radiusCard;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        button: true,
        child: Material(
          // The group's own fill is the same gray in Mornye, so the choice
          // takes the next surface step to stay visible.
          color: selected
              ? scheme.surfaceContainerHighest
              : settingsGroupColor(context),
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  if (selected)
                    AppIcon(Icons.check, size: 20, color: scheme.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SortDirectionToggle extends StatelessWidget {
  const _SortDirectionToggle({
    required this.ascending,
    required this.enabled,
    required this.onChanged,
  });

  final bool ascending;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final choice = SizedBox(
      width: 150,
      child: context.isMornye
          ? MornyeSegmentedControl(
              labels: const ['ASC', 'DESC'],
              selectedIndex: ascending ? 0 : 1,
              onChanged: (index) => onChanged(index == 0),
              samplesBackdrop: false,
              compact: true,
            )
          : SettingsSegmentedChoice<bool>(
              selected: ascending,
              onChanged: onChanged,
              enabled: enabled,
              options: const [
                SettingsSegmentOption(value: true, label: 'ASC'),
                SettingsSegmentOption(value: false, label: 'DESC'),
              ],
            ),
    );
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: IgnorePointer(ignoring: !enabled, child: choice),
    );
  }
}
