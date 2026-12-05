part of 'appearance_settings_page.dart';

class _ColorPalettePicker extends StatelessWidget {
  final int currentColor;
  final ValueChanged<Color> onColorSelected;
  const _ColorPalettePicker({
    required this.currentColor,
    required this.onColorSelected,
  });

  static const _colors = [
    Color(0xFF1DB954),
    Color(0xFF6750A4),
    Color(0xFF0061A4),
    Color(0xFF006E1C),
    Color(0xFFBA1A1A),
    Color(0xFF984061),
    Color(0xFF7D5260),
    Color(0xFF006874),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _colors.map((color) {
          final isSelected = color.toARGB32() == currentColor;
          final colorHex = color
              .toARGB32()
              .toRadixString(16)
              .padLeft(8, '0')
              .toUpperCase();
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: context.l10n.appearanceSelectAccentColor(colorHex),
              child: GestureDetector(
                onTap: () => onColorSelected(color),
                child: _ColorPaletteItem(color: color, isSelected: isSelected),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ColorPaletteItem extends StatelessWidget {
  final Color color;
  final bool isSelected;

  const _ColorPaletteItem({required this.color, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: color,
      brightness: Theme.of(context).brightness,
    );
    final size = 64.0;

    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: Container(color: scheme.primaryContainer)),
                    Expanded(child: Container(color: scheme.tertiaryContainer)),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(color: scheme.secondaryContainer),
                    ),
                    Expanded(child: Container(color: scheme.surfaceContainer)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (isSelected)
          Positioned.fill(
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: AppIcon(Icons.check, size: 16, color: scheme.primary),
              ),
            ),
          ),
      ],
    );
  }
}

class _ThemeModeSelector extends StatelessWidget {
  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onChanged;
  const _ThemeModeSelector({
    required this.currentMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SettingsSegmentedChoice<ThemeMode>(
        selected: currentMode,
        onChanged: onChanged,
        options: [
          SettingsSegmentOption(
            value: ThemeMode.system,
            icon: Icons.brightness_auto,
            label: context.l10n.appearanceThemeSystem,
          ),
          SettingsSegmentOption(
            value: ThemeMode.light,
            icon: Icons.light_mode,
            label: context.l10n.appearanceThemeLight,
          ),
          SettingsSegmentOption(
            value: ThemeMode.dark,
            icon: Icons.dark_mode,
            label: context.l10n.appearanceThemeDark,
          ),
        ],
      ),
    );
  }
}

/// Scales the whole app. The size applies when the slider is released, so
/// the slider does not move under the pointer while it is dragged.
class _InterfaceSizeSlider extends ConsumerWidget {
  const _InterfaceSizeSlider();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SettingsPercentSlider(
      sliderKey: const ValueKey('interface-size-slider'),
      title: l10n.appearanceInterfaceSize,
      description: l10n.appearanceInterfaceSizeDescription,
      lowLabel: l10n.appearanceInterfaceSizeSmaller,
      highLabel: l10n.appearanceInterfaceSizeLarger,
      min: minInterfaceScale,
      max: maxInterfaceScale,
      divisions: 10,
      saved: ref.watch(
        settingsProvider.select((settings) => settings.interfaceScale),
      ),
      onCommitted: ref.read(settingsProvider.notifier).setInterfaceScale,
    );
  }
}

/// How fast the app's own motion plays ([MotionPace]), in quarter steps
/// from half to twice the designed speed.
class _AnimationSpeedSlider extends ConsumerWidget {
  const _AnimationSpeedSlider();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SettingsPercentSlider(
      sliderKey: const ValueKey('animation-speed-slider'),
      title: l10n.appearanceAnimationSpeed,
      description: l10n.appearanceAnimationSpeedDescription,
      lowLabel: l10n.appearanceAnimationSpeedSlower,
      highLabel: l10n.appearanceAnimationSpeedFaster,
      min: minAnimationSpeed,
      max: maxAnimationSpeed,
      divisions: 6,
      saved: ref.watch(
        settingsProvider.select((settings) => settings.animationSpeed),
      ),
      onCommitted: ref.read(settingsProvider.notifier).setAnimationSpeed,
    );
  }
}

class _HistoryViewSelector extends StatelessWidget {
  final String currentMode;
  final ValueChanged<String> onChanged;
  const _HistoryViewSelector({
    required this.currentMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final content = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
            child: Text(
              context.l10n.appearanceHistoryView,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SettingsSegmentedChoice<String>(
            selected: currentMode,
            onChanged: onChanged,
            semanticLabel: context.l10n.appearanceHistoryView,
            options: [
              SettingsSegmentOption(
                value: 'list',
                icon: Icons.view_list,
                label: context.l10n.appearanceHistoryViewList,
              ),
              SettingsSegmentOption(
                value: 'grid',
                icon: Icons.grid_view,
                label: context.l10n.appearanceHistoryViewGrid,
              ),
            ],
          ),
        ],
      ),
    );
    return SettingsSearchTarget(
      label: context.l10n.appearanceHistoryView,
      child: content,
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  final String currentLocale;
  final ValueChanged<String> onChanged;
  const _LanguageSelector({
    required this.currentLocale,
    required this.onChanged,
  });

  String _getLanguageName(String code) {
    for (final lang in appLanguageChoices) {
      if (lang.$1 == code) return lang.$2;
    }
    return code;
  }

  @override
  Widget build(BuildContext context) {
    // The desktop Settings form lists the languages in a pop-up.
    if (MornyeSettingsForm.of(context)) {
      return SettingsChoiceItem<String>(
        icon: Icons.language,
        title: context.l10n.appearanceLanguage,
        selected: currentLocale,
        choices: [
          for (final lang in supportedLanguageChoices)
            AppChoice(lang.$1, lang.$3, lang.$2),
        ],
        onSelected: onChanged,
      );
    }
    // The shared row, so it lines up with the other Settings rows.
    return SettingsItem(
      icon: Icons.language,
      title: context.l10n.appearanceLanguage,
      subtitle: _getLanguageName(currentLocale),
      onTap: () => _showLanguagePicker(context),
      showDivider: false,
    );
  }

  void _showLanguagePicker(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    showAppScrollableBottomSheet<void>(
      context: context,
      title: context.l10n.appearanceLanguage,
      builder: (context, controller) => ListView.builder(
        controller: controller,
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: supportedLanguageChoices.length,
        itemBuilder: (context, index) {
          final lang = supportedLanguageChoices[index];
          final isSelected = currentLocale == lang.$1;
          return ConnectedGroupRow(
            index: index,
            count: supportedLanguageChoices.length,
            child: AppSheetOption(
              leading: AppIcon(
                lang.$3,
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              title: Text(
                lang.$2,
                style: TextStyle(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              trailing: isSelected
                  ? AppIcon(Icons.check, color: colorScheme.primary)
                  : null,
              onTap: () {
                onChanged(lang.$1);
                Navigator.pop(context);
              },
            ),
          );
        },
      ),
    );
  }
}
