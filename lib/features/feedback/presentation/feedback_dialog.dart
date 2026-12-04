import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/errors/failure.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../data/feedback_api.dart';

final feedbackApiProvider =
    Provider<FeedbackApi>((ref) => FeedbackApi(ref.watch(dioProvider)));

/// The unsent message and email. Kept when the box is put aside, so it
/// opens again where the user left off; Cancel and sending clear it.
class FeedbackDraft extends Notifier<({String message, String email})> {
  @override
  ({String message, String email}) build() => (message: '', email: '');

  void set(String message, String email) =>
      state = (message: message, email: email);

  void clear() => set('', '');
}

final feedbackDraftProvider =
    NotifierProvider<FeedbackDraft, ({String message, String email})>(
        FeedbackDraft.new);

/// Message box to the developer; the email is optional, for a reply.
Future<void> showFeedbackDialog(BuildContext context) => showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const _FeedbackDialog(),
    );

class _FeedbackDialog extends ConsumerStatefulWidget {
  const _FeedbackDialog();

  @override
  ConsumerState<_FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends ConsumerState<_FeedbackDialog> {
  late final _draft = ref.read(feedbackDraftProvider);
  late final _message = TextEditingController(text: _draft.message);
  late final _email = TextEditingController(text: _draft.email);
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    _email.dispose();
    super.dispose();
  }

  bool get _emailValid {
    final email = _email.text.trim();
    return email.isEmpty ||
        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  void _edited() {
    ref.read(feedbackDraftProvider.notifier).set(_message.text, _email.text);
    setState(() {});
  }

  bool get _canSend =>
      !_sending && _message.text.trim().isNotEmpty && _emailValid;

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(feedbackApiProvider).send(
            message: _message.text.trim(),
            email: _email.text.trim(),
          );
      ref.read(feedbackDraftProvider.notifier).clear();
      if (mounted) setState(() => _sent = true);
    } on Failure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final error = _error;
    void close() => Navigator.of(context).pop();
    void cancel() {
      ref.read(feedbackDraftProvider.notifier).clear();
      close();
    }

    if (_sent) {
      final email = _email.text.trim();
      return ContentDialog(
        constraints: const BoxConstraints(maxWidth: 360),
        content: Row(
          children: [
            Icon(WindowsIcons.completed_solid,
                size: 24, color: palette.highlight),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Message sent', style: typography.bodyStrong),
                  Text(
                    email.isEmpty
                        ? 'Thank you for your feedback.'
                        : 'Thank you. The reply will go to $email.',
                    style: typography.body?.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [FilledButton(onPressed: close, child: const Text('Close'))],
      );
    }

    return ContentDialog(
      constraints: const BoxConstraints(maxWidth: 440),
      title: Row(
        children: [
          const Expanded(child: Text('Send feedback')),
          Tooltip(
            message: 'Put aside, your message is kept',
            child: IconButton(
              icon: Icon(WindowsIcons.chrome_minimize,
                  size: 12, color: palette.muted),
              onPressed: close,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Found a problem or have an idea? Write it here and it goes '
              'straight to the developer.',
              style: typography.body?.copyWith(color: palette.muted),
            ),
            const SizedBox(height: 16),
            InfoLabel(
              label: 'Message',
              child: TextBox(
                controller: _message,
                autofocus: true,
                minLines: 4,
                maxLines: 8,
                maxLength: 2000,
                placeholder: 'What happened, or what would you like to see?',
                onChanged: (_) => _edited(),
              ),
            ),
            const SizedBox(height: 12),
            InfoLabel(
              label: 'Your email (optional, for a reply)',
              child: TextBox(
                controller: _email,
                placeholder: 'name@example.com',
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => _edited(),
                onSubmitted: (_) {
                  if (_canSend) _send();
                },
              ),
            ),
            if (!_emailValid)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Check the email address, or leave it empty.',
                    style:
                        typography.caption?.copyWith(color: AppColors.warning)),
              ),
            if (error != null) ...[
              const SizedBox(height: 12),
              InfoBar(
                title: const Text('Not sent'),
                content: Text(error),
                severity: InfoBarSeverity.warning,
              ),
            ],
          ],
        ),
      ),
      actions: [
        Button(onPressed: cancel, child: const Text('Cancel')),
        FilledButton(
          onPressed: _canSend ? _send : null,
          child: _sending
              ? const SizedBox(
                  width: 16, height: 16, child: ProgressRing(strokeWidth: 2))
              : Text(error == null ? 'Send' : 'Try again'),
        ),
      ],
    );
  }
}
