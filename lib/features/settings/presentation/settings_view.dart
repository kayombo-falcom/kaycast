import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/filter_chip.dart';
import '../../../shared/widgets/smooth_scroll_controller.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../catalog/presentation/country_picker_dialog.dart';
import '../../catalog/presentation/sidebar/refresh_button.dart';
import '../../feedback/presentation/feedback_dialog.dart';
import '../../library/presentation/library_providers.dart';
import 'about_dialog.dart';
import 'theme_mode_provider.dart';

/// Appearance, channels, saved data and help in one place.
class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  final _scroll = SmoothScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Asks before running [clear], which can't be undone.
  Future<void> _confirmClear(
      String title, String message, Future<void> Function() clear) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ContentDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          Button(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await clear();
  }

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final themeMode = ref.watch(themeModeProvider);
    final code = ref.watch(homeCountryProvider);
    final country = ref
        .watch(countriesProvider)
        .value
        ?.where((c) => c.code == code)
        .firstOrNull;
    final updated = ref.watch(lastUpdatedProvider).value;
    final watched = ref.watch(historyProvider).value?.length ?? 0;
    final favorites = ref.watch(favoritesProvider).value?.length ?? 0;

    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      children: [
        Text('Settings', style: typography.title),
        const SizedBox(height: 20),
        _Section(title: 'Appearance', rows: [
          _Row(
            label: 'Theme',
            detail: 'System follows your Windows setting.',
            action: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (mode, label) in const [
                  (ThemeMode.system, 'System'),
                  (ThemeMode.light, 'Light'),
                  (ThemeMode.dark, 'Dark'),
                ])
                  FilterChip(
                    label: label,
                    selected: themeMode == mode,
                    onPressed: () =>
                        ref.read(themeModeProvider.notifier).set(mode),
                  ),
              ],
            ),
          ),
        ]),
        _Section(title: 'Channels', rows: [
          _Row(
            label: 'Home country',
            detail: country == null
                ? 'None. KayCast opens with channels from around the world.'
                : 'KayCast opens with channels from ${country.name}.',
            action: Button(
              onPressed: () => showCountryPicker(context, home: true),
              child: Text(country == null ? 'Choose' : 'Change'),
            ),
          ),
          _Row(
            label: 'Channel list',
            detail: updated == null
                ? 'Not downloaded yet'
                : 'Updated ${_date(updated)}',
            action: const RefreshButton(),
          ),
        ]),
        _Section(
          title: 'Your data',
          note: 'Your favorites and watch history are saved only on this PC.',
          rows: [
            _Row(
              label: 'Watch history',
              detail: watched == 0 ? 'Empty' : '$watched channels watched',
              action: Button(
                onPressed: watched == 0
                    ? null
                    : () => _confirmClear(
                          'Clear watch history?',
                          'Recently watched and Continue watching will be '
                              'emptied. Favorites stay.',
                          ref.read(historyProvider.notifier).clear,
                        ),
                child: const Text('Clear'),
              ),
            ),
            _Row(
              label: 'Favorites',
              detail: favorites == 0 ? 'Empty' : '$favorites favorites',
              action: Button(
                onPressed: favorites == 0
                    ? null
                    : () => _confirmClear(
                          'Clear favorites?',
                          'All $favorites favorites will be removed. '
                              'Watch history stays.',
                          ref.read(favoritesProvider.notifier).clear,
                        ),
                child: const Text('Clear'),
              ),
            ),
          ],
        ),
        _Section(title: 'Help', rows: [
          _Row(
            label: 'Send feedback',
            detail: 'Report a problem or suggest an idea.',
            action: Button(
              onPressed: () => showFeedbackDialog(context),
              child: const Text('Write a message'),
            ),
          ),
          _Row(
            label: 'About KayCast',
            detail: 'Version, developer and credits.',
            action: Button(
              onPressed: () => showAboutKayCast(context),
              child: const Text('About'),
            ),
          ),
        ]),
      ],
    );
  }

  static String _date(DateTime time) {
    final local = time.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.day}/${local.month}/${local.year} at '
        '${two(local.hour)}:${two(local.minute)}';
  }
}

/// A titled card of setting rows, with an optional [note] under the title.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows, this.note});

  final String title;
  final String? note;
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final note = this.note;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title,
              style: typography.bodyStrong?.copyWith(color: palette.muted)),
          if (note != null) ...[
            const SizedBox(height: 2),
            Text(note,
                style: typography.caption?.copyWith(color: palette.muted)),
          ],
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: palette.surface.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.panel),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) Container(height: 1, color: palette.border),
                  rows[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One setting: name and explanation on the left, its control on the right.
/// The control moves under the text in a narrow window.
class _Row extends StatelessWidget {
  const _Row({required this.label, required this.detail, required this.action});

  final String label;
  final String detail;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: typography.bodyStrong),
        const SizedBox(height: 2),
        Text(detail, style: typography.caption?.copyWith(color: palette.muted)),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < 420
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [text, const SizedBox(height: 10), action],
              )
            : Row(
                children: [
                  Expanded(child: text),
                  const SizedBox(width: 16),
                  action,
                ],
              ),
      ),
    );
  }
}
