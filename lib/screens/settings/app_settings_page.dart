import 'package:material_ui/material_ui.dart';
import 'package:mornye/theme/mornye_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mornye/l10n/l10n.dart';
import 'package:mornye/models/settings.dart';
import 'package:mornye/providers/settings_provider.dart';
import 'package:mornye/utils/nav_bar_inset.dart';
import 'package:mornye/widgets/settings_group.dart';
import 'package:mornye/widgets/app_icon.dart';
import 'package:mornye/widgets/app_sliver_header.dart';

class AppSettingsPage extends ConsumerWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MornyeSettingsTheme(
      child: PopScope(
        canPop: true,
        child: Scaffold(
          body: CustomScrollView(
            slivers: [
              AppSliverHeader.page(title: context.l10n.settingsApp),

              SliverToBoxAdapter(
                child: SettingsGroup(
                  connected: true,
                  children: [
                    SettingsSegmentedRow(
                      icon: Icons.tab_outlined,
                      title: context.l10n.optionsStartupTab,
                      description: context.l10n.optionsStartupTabSubtitle,
                      labels: {
                        StartupTab.home.name: context.l10n.navHome,
                        StartupTab.search.name: context.l10n.mornyeSearch,
                        StartupTab.library.name: context.l10n.navLibrary,
                        if (settings.showsRadioTab)
                          StartupTab.radio.name: context.l10n.navRadio,
                      },
                      selected: settings.effectiveStartupTab.name,
                      onChanged: (name) => ref
                          .read(settingsProvider.notifier)
                          .setStartupTab(StartupTab.values.byName(name)),
                      showDivider: true,
                    ),
                    SettingsSwitchItem(
                      icon: Icons.extension_outlined,
                      title: context.l10n.optionsExtensionStore,
                      subtitle: context.l10n.optionsExtensionStoreSubtitle,
                      value: settings.showExtensionStore,
                      onChanged: (v) => ref
                          .read(settingsProvider.notifier)
                          .setShowExtensionStore(v),
                    ),
                    SettingsSwitchItem(
                      icon: Icons.update,
                      title: context.l10n.optionsAutoUpdateExtensions,
                      subtitle:
                          context.l10n.optionsAutoUpdateExtensionsSubtitle,
                      value: settings.autoUpdateExtensions,
                      onChanged: (v) => ref
                          .read(settingsProvider.notifier)
                          .setAutoUpdateExtensions(v),
                    ),
                    _VerificationBrowserModeSelector(
                      currentMode: settings.extensionVerificationBrowserMode,
                      onChanged: (mode) => ref
                          .read(settingsProvider.notifier)
                          .setExtensionVerificationBrowserMode(mode),
                    ),
                    SettingsSwitchItem(
                      icon: Icons.system_update_outlined,
                      title: context.l10n.optionsCheckUpdates,
                      subtitle: context.l10n.optionsCheckUpdatesSubtitle,
                      value: settings.checkForUpdates,
                      onChanged: (v) => ref
                          .read(settingsProvider.notifier)
                          .setCheckForUpdates(v),
                      showDivider: settings.checkForUpdates,
                    ),
                    if (settings.checkForUpdates)
                      _UpdateChannelSelector(
                        currentChannel: settings.updateChannel,
                        onChanged: (v) => ref
                            .read(settingsProvider.notifier)
                            .setUpdateChannel(v),
                      ),
                  ],
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
              const NavBarSliverSpacer(),
            ],
          ),
        ),
      ),
    );
  }

}

class _UpdateChannelSelector extends StatelessWidget {
  final String currentChannel;
  final ValueChanged<String> onChanged;
  const _UpdateChannelSelector({
    required this.currentChannel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // The shared row, so the title lines up with the rows around it.
    return SettingsSegmentedRow(
      icon: Icons.new_releases_outlined,
      title: context.l10n.optionsUpdateChannel,
      description: currentChannel == 'preview'
          ? context.l10n.optionsUpdateChannelPreview
          : context.l10n.optionsUpdateChannelStable,
      labels: {
        'stable': context.l10n.channelStable,
        'preview': context.l10n.channelPreview,
      },
      selected: currentChannel == 'preview' ? 'preview' : 'stable',
      onChanged: onChanged,
      footer: Row(
        children: [
          AppIcon(
            Icons.info_outline,
            size: 16,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.optionsUpdateChannelWarning,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationBrowserModeSelector extends StatelessWidget {
  final String currentMode;
  final ValueChanged<String> onChanged;

  const _VerificationBrowserModeSelector({
    required this.currentMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final external = currentMode == 'external_first';
    return SettingsSegmentedRow(
      icon: Icons.open_in_browser,
      title: context.l10n.extensionVerificationBrowserTitle,
      description: external
          ? context.l10n.extensionVerificationBrowserSubtitleExternal
          : context.l10n.extensionVerificationBrowserSubtitleInApp,
      labels: {
        'external_first': context.l10n.extensionVerificationBrowserExternal,
        'in_app_first': context.l10n.extensionVerificationBrowserInApp,
      },
      selected: external ? 'external_first' : 'in_app_first',
      onChanged: onChanged,
      showDivider: true,
    );
  }
}
