import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/game_palette.dart';
import 'reminder_permission.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.settings, style: text.headlineSmall),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(t.theme, style: text.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            children: [
              for (final (i, palette) in GamePalette.all.indexed)
                _PaletteChip(palette: palette, selected: settings.themeIndex == i, onTap: () => controller.setTheme(i)),
            ],
          ),
          const SizedBox(height: 28),
          Text(t.language, style: text.titleMedium),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'en', label: Text('English')),
              ButtonSegment(value: 'gu', label: Text('ગુજરાતી')),
            ],
            selected: {settings.languageCode},
            onSelectionChanged: (choice) => controller.setLanguage(choice.single),
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.sound, style: text.bodyLarge),
            value: settings.sound,
            onChanged: controller.setSound,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.vibration, style: text.bodyLarge),
            value: settings.vibration,
            onChanged: controller.setVibration,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.pathGuides, style: text.bodyLarge),
            subtitle: Text(t.pathGuidesInfo, style: text.bodyMedium),
            value: settings.pathGuides,
            onChanged: controller.setPathGuides,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.reminders, style: text.bodyLarge),
            subtitle: Text(t.remindersInfo, style: text.bodyMedium),
            value: settings.reminders,
            onChanged: (on) async {
              final allowed = await ref.read(reminderPermissionProvider).setReminders(on);
              if (allowed || !context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.notificationsBlocked)));
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.howToPlay, style: text.bodyLarge),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/intro'),
          ),
        ],
      ),
    );
  }
}

/// A round swatch: the palette's paper with a dot of its ink.
class _PaletteChip extends StatelessWidget {
  const _PaletteChip({required this.palette, required this.selected, required this.onTap});

  final GamePalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: palette.paper,
          shape: BoxShape.circle,
          border: Border.all(color: selected ? context.palette.accent : context.palette.dot, width: selected ? 4 : 2),
        ),
        alignment: Alignment.center,
        child: CircleAvatar(radius: 9, backgroundColor: palette.ink),
      ),
    ),
  );
}
