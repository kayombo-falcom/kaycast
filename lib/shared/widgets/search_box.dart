import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';

/// Rounded search field with a soft border that firms up on focus.
class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.placeholder,
    required this.onChanged,
    this.onSubmitted,
    this.controller,
    this.autofocus = false,
  });

  final String placeholder;
  final ValueChanged<String> onChanged;

  /// Enter pressed, for example to open the first match.
  final ValueChanged<String>? onSubmitted;

  /// Only needed to start with text, for example a query carried over.
  final TextEditingController? controller;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return TextBox(
      controller: controller,
      autofocus: autofocus,
      placeholder: placeholder,
      prefix: Padding(
        padding: const EdgeInsetsDirectional.only(start: 10),
        child: Icon(WindowsIcons.search, size: 14, color: palette.muted),
      ),
      highlightColor: Colors.transparent,
      unfocusedColor: Colors.transparent,
      decoration: WidgetStateProperty.resolveWith(
        (states) => BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(
            color: states.contains(WidgetState.focused)
                ? palette.highlight
                : palette.border,
          ),
        ),
      ),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}
