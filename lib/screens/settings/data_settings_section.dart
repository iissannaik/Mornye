import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mornye/l10n/l10n.dart';
import 'package:mornye/providers/download_queue_provider.dart';
import 'package:mornye/providers/settings_provider.dart';
import 'package:mornye/widgets/app_alert_dialog.dart';
import 'package:mornye/widgets/app_loading_indicator.dart';
import 'package:mornye/widgets/app_snack_bar.dart';
import 'package:mornye/widgets/settings_group.dart';

/// Download history and storage data actions, shown with Storage & Cache.
class DataSettingsSection extends ConsumerWidget {
  const DataSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final hasHistory = ref.watch(
      downloadHistoryProvider.select((state) => state.totalCount > 0),
    );
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSectionHeader(title: context.l10n.sectionData),
        SettingsGroup(
          connected: true,
          children: [
            SettingsItem(
              icon: Icons.cleaning_services_outlined,
              title: context.l10n.cleanupOrphanedDownloads,
              subtitle: context.l10n.cleanupOrphanedDownloadsSubtitle,
              trailing: const SizedBox.shrink(),
              onTap: () => _cleanupOrphanedDownloads(context, ref),
            ),
            SettingsDimmed(
              enabled: hasHistory,
              child: SettingsItem(
                icon: Icons.delete_forever_outlined,
                title: context.l10n.optionsClearHistory,
                subtitle: hasHistory
                    ? context.l10n.optionsClearHistorySubtitle
                    : context.l10n.queueEmptyHistory,
                onTap: hasHistory
                    ? () => _showClearHistoryDialog(context, ref, colorScheme)
                    : null,
              ),
            ),
            SettingsSwitchItem(
              icon: Icons.history_toggle_off_outlined,
              title: context.l10n.settingsSaveDownloadHistory,
              subtitle: context.l10n.settingsSaveDownloadHistorySubtitle,
              value: settings.saveDownloadHistory,
              onChanged: (enabled) {
                if (enabled) {
                  ref.read(settingsProvider.notifier).setSaveDownloadHistory(true);
                  return;
                }
                final containsHistory = ref
                    .read(downloadHistoryProvider)
                    .items
                    .isNotEmpty;
                if (containsHistory) {
                  _showDisableHistoryDialog(context, ref, colorScheme);
                  return;
                }
                ref.read(settingsProvider.notifier).setSaveDownloadHistory(false);
              },
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  void _showDisableHistoryDialog(
    BuildContext context,
    WidgetRef ref,
    ColorScheme colorScheme,
  ) {
    showAppDialog<void>(
      context: context,
      builder: (context) => AppAlertDialog(
        title: Text(context.l10n.dialogDisableHistoryTitle),
        content: Text(context.l10n.dialogDisableHistoryMessage),
        actions: [
          AppDialogAction(
            isDefault: true,
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.dialogCancel),
          ),
          AppDialogAction(
            isDestructive: true,
            onPressed: () {
              ref.read(downloadHistoryProvider.notifier).clearHistory();
              ref.read(settingsProvider.notifier).setSaveDownloadHistory(false);
              Navigator.pop(context);
              showAppSnackBar(
                context,
                content: Text(context.l10n.snackbarHistoryCleared),
              );
            },
            style: TextButton.styleFrom(foregroundColor: colorScheme.error),
            child: Text(context.l10n.dialogDisableAndClear),
          ),
        ],
      ),
    );
  }

  void _showClearHistoryDialog(
    BuildContext context,
    WidgetRef ref,
    ColorScheme colorScheme,
  ) {
    showAppDialog<void>(
      context: context,
      builder: (context) => AppAlertDialog(
        title: Text(context.l10n.dialogClearHistoryTitle),
        content: Text(context.l10n.dialogClearHistoryMessage),
        actions: [
          AppDialogAction(
            isDefault: true,
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.dialogCancel),
          ),
          AppDialogAction(
            isDestructive: true,
            onPressed: () {
              ref.read(downloadHistoryProvider.notifier).clearHistory();
              Navigator.pop(context);
              showAppSnackBar(
                context,
                content: Text(context.l10n.snackbarHistoryCleared),
              );
            },
            style: TextButton.styleFrom(foregroundColor: colorScheme.error),
            child: Text(context.l10n.dialogClear),
          ),
        ],
      ),
    );
  }

  Future<void> _cleanupOrphanedDownloads(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final dialogNavigator = Navigator.of(context, rootNavigator: true);
    showAppDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AppAlertDialog(
        content: Row(
          children: [
            const AppLoadingIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(context.l10n.cleanupOrphanedDownloads)),
          ],
        ),
      ),
    );
    try {
      final removed = await ref
          .read(downloadHistoryProvider.notifier)
          .cleanupOrphanedDownloads();
      dialogNavigator.pop();
      if (context.mounted) {
        showAppSnackBar(
          context,
          content: Text(
            removed > 0
                ? context.l10n.cleanupOrphanedDownloadsResult(removed)
                : context.l10n.cleanupOrphanedDownloadsNone,
          ),
        );
      }
    } catch (error) {
      dialogNavigator.pop();
      if (context.mounted) {
        showAppSnackBar(
          context,
          content: Text(context.l10n.snackbarError(context.friendlyError(error))),
        );
      }
    }
  }
}

class DetailedLoggingSetting extends ConsumerWidget {
  const DetailedLoggingSetting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return SettingsSwitchItem(
      icon: Icons.bug_report_outlined,
      title: context.l10n.optionsDetailedLogging,
      subtitle: settings.enableLogging
          ? context.l10n.optionsDetailedLoggingOn
          : context.l10n.optionsDetailedLoggingOff,
      value: settings.enableLogging,
      onChanged: (value) =>
          ref.read(settingsProvider.notifier).setEnableLogging(value),
      showDivider: false,
    );
  }
}
