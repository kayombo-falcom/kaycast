import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';

/// Rounded search field with a soft border that firms up on focus.
class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.placeholder,
    required this.onChanged,
  });

  final String placeholder;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return TextBox(
      placeholder: placeholder,
      prefix: Padding(
        padding: const EdgeInsetsDirectional.only(start: 10),
        child: Icon(FluentIcons.search, size: 14, color: palette.muted),
      ),
      highlightColor: Colors.transparent,
      unfocusedColor: Colors.transparent,
      decoration: WidgetStateProperty.resolveWith(
        (states) => BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(
            color: states.contains(WidgetState.focused)
                ? palette.muted
                : palette.border,
          ),
        ),
      ),
      onChanged: onChanged,
    );
  }
}
