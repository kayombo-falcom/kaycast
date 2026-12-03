import 'package:fluent_ui/fluent_ui.dart';

/// Centered message for empty, loading and error states.
class MessageView extends StatelessWidget {
  const MessageView(this.message, {super.key})
      : loading = false,
        onRetry = null;

  const MessageView.loading(this.message, {super.key})
      : loading = true,
        onRetry = null;

  const MessageView.error(this.message, {super.key, this.onRetry})
      : loading = false;

  final String message;
  final bool loading;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading) ...[const ProgressRing(), const SizedBox(height: 12)],
            Text(message, textAlign: TextAlign.center),
            if (retry != null) ...[
              const SizedBox(height: 12),
              Button(onPressed: retry, child: const Text('Try again')),
            ],
          ],
        ),
      ),
    );
  }
}
