import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:relay/app/mail_store.dart';
import 'package:relay/models/mail_models.dart';

Future<void> showCompose(BuildContext context, {Mail? replyTo, Mail? forward}) {
  final form = _ComposeForm(replyTo: replyTo, forward: forward);
  final title = Text(replyTo != null ? 'Reply' : (forward != null ? 'Forward' : 'New message'));
  if (context.breakpoint.isMobile) {
    return showBottomSheet<void>(
      context: context,
      builder: (sheet) => BottomSheet(title: title, body: form),
    );
  }
  return showDialog<void>(
    context: context,
    builder: (dialog) => Dialog(
      title: title,
      body: SizedBox(width: 560, child: form),
    ),
  );
}

class _ComposeForm extends StatefulWidget {
  const _ComposeForm({this.replyTo, this.forward});

  final Mail? replyTo;
  final Mail? forward;

  @override
  State<_ComposeForm> createState() => _ComposeFormState();
}

class _ComposeFormState extends State<_ComposeForm> {
  final _formKey = GlobalKey<FormState>();
  late final _to = TextEditingController(text: widget.replyTo?.from.email ?? '');
  late final _subject = TextEditingController(
    text: switch ((widget.replyTo, widget.forward)) {
      (final reply?, _) => 'Re: ${reply.subject}',
      (_, final forward?) => 'Fwd: ${forward.subject}',
      _ => '',
    },
  );
  late final _body = TextEditingController(
    text: widget.forward == null
        ? ''
        : '\n\n---------- Forwarded message ----------\nFrom: ${widget.forward!.from.name}\n\n${widget.forward!.body}',
  );

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _to.dispose();
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  List<String> get _recipients =>
      _to.text.split(RegExp(r'[,\s]+')).where((part) => part.isNotEmpty).toList();

  void _send() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final recipients = _recipients;
    MailStore.instance.send(
      to: [for (final email in recipients) Person(name: email.split('@').first, email: email)],
      subject: _subject.text.trim(),
      body: _body.text.trim(),
    );
    Navigator.pop(context);
    ToastManager.show(
      context,
      title: Text('Message sent to ${recipients.join(', ')}'),
      color: ColorRoleToken.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormScope(
      formKey: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Input(
            controller: _to,
            autofocus: widget.replyTo == null,
            label: const Text('To'),
            placeholder: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            validator: (_) {
              final recipients = _recipients;
              if (recipients.isEmpty) return 'Add at least one recipient';
              final invalid = recipients.where((email) => !_email.hasMatch(email));
              return invalid.isEmpty ? null : '${invalid.first} isn’t a valid address';
            },
          ),
          Input(
            controller: _subject,
            label: const Text('Subject'),
            placeholder: 'What’s it about?',
          ),
          TextArea(
            controller: _body,
            label: const Text('Message'),
            placeholder: 'Write your message…',
            minLines: 6,
            maxLines: 12,
          ),
          Row(
            spacing: 8,
            children: [
              IconButton(
                variant: ButtonVariant.ghost,
                size: ButtonSize.sm,
                semanticLabel: 'Attach a file',
                onPressed: () => ToastManager.show(
                  context,
                  title: const Text('Attachments are disabled in the demo'),
                ),
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedAttachment01),
              ),
              const Spacer(),
              Button.ghost(
                onPressed: () {
                  Navigator.pop(context);
                  ToastManager.show(context, title: const Text('Draft discarded'));
                },
                child: const Text('Discard'),
              ),
              Button.primary(
                onPressed: _send,
                leading: const HugeIcon(icon: HugeIcons.strokeRoundedSent),
                child: const Text('Send'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
