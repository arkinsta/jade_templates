import 'package:intl/intl.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:relay/models/mail_models.dart';

abstract final class RelayData {
  static const me = Person(name: 'Elena Varga', email: 'elena@northfield.studio');

  static final DateTime now = DateTime(2026, 11, 6, 10, 42);

  static const work = MailLabel('Work', ColorRoleToken.accent);
  static const finance = MailLabel('Finance', ColorRoleToken.success);
  static const travel = MailLabel('Travel', ColorRoleToken.warning);
  static const personal = MailLabel('Personal', ColorRoleToken.danger);

  static const labels = [work, finance, travel, personal];

  static const _marco = Person(name: 'Marco Bellini', email: 'marco@northfield.studio');
  static const _aisha = Person(name: 'Aisha Rahman', email: 'aisha@lumenlabs.io');
  static const _tom = Person(name: 'Tom Okonkwo', email: 'tom@northfield.studio');
  static const _ledger = Person(name: 'Ledgerline Billing', email: 'billing@ledgerline.com');
  static const _skyway = Person(name: 'Skyway Air', email: 'trips@skywayair.com');
  static const _june = Person(name: 'June Park', email: 'june.park@mail.com');
  static const _figment = Person(name: 'Figment Weekly', email: 'digest@figment.news');
  static const _sven = Person(name: 'Sven Halvorsen', email: 'sven@arcticprint.no');
  static const _nora = Person(name: 'Nora Ellis', email: 'nora@northfield.studio');
  static const _hr = Person(name: 'People Team', email: 'people@northfield.studio');
  static const _mom = Person(name: 'Ilona Varga', email: 'ilona.varga@mail.com');
  static const _gallery = Person(name: 'Gallery North', email: 'events@gallerynorth.org');

  static final mails = <Mail>[
    Mail(
      id: 'm1',
      from: _marco,
      to: [me, _tom],
      subject: 'Launch recap and next steps',
      sent: now.subtract(const Duration(minutes: 21)),
      folder: Folder.inbox,
      unread: true,
      labels: [work],
      attachments: [
        Attachment(name: 'launch-review.pdf', size: '2.4 MB'),
        Attachment(name: 'metrics-week-1.csv', size: '86 KB'),
      ],
      body:
          'Hi Elena,\n\n'
          'Quick recap from this morning so we have it in writing. We locked the public launch for '
          'Tuesday the 24th and agreed on the three things that must ship: the onboarding tour, the new '
          'billing flow and the analytics overview.\n\n'
          'Tom and I will own the go/no-go checklist. Could you send me the final copy for the tour by '
          'Thursday? I attached the review deck and the first week of beta metrics.\n\n'
          'Thanks,\nMarco',
    ),
    Mail(
      id: 'm2',
      from: _aisha,
      to: [me],
      subject: 'Contract draft for the Lumen rebrand',
      sent: now.subtract(const Duration(hours: 1, minutes: 12)),
      folder: Folder.inbox,
      unread: true,
      starred: true,
      labels: [work],
      attachments: [Attachment(name: 'lumen-sow-v3.docx', size: '312 KB')],
      body:
          'Hello Elena,\n\n'
          'As promised, here is the updated statement of work. I folded in your notes on the '
          'discovery phase and split the identity work into two milestones so the invoices line up '
          'with your quarter.\n\n'
          'If the scope looks right, I can get it countersigned by Friday.\n\n'
          'Best,\nAisha',
    ),
    Mail(
      id: 'm3',
      from: _ledger,
      to: [me],
      subject: 'Invoice INV-2291 is due in 3 days',
      sent: now.subtract(const Duration(hours: 3)),
      folder: Folder.inbox,
      labels: [finance],
      body:
          'Your invoice INV-2291 for \$2,480.00 is due on November 9.\n\n'
          'You can pay by card or bank transfer from your billing page. If you have already paid, '
          'you can ignore this message.',
    ),
    Mail(
      id: 'm4',
      from: _skyway,
      to: [me],
      subject: 'Your trip to Lisbon: boarding passes',
      sent: now.subtract(const Duration(hours: 20)),
      folder: Folder.inbox,
      labels: [travel],
      attachments: [Attachment(name: 'boarding-pass-SW482.pdf', size: '148 KB')],
      body:
          'You are checked in for flight SW482 from Budapest to Lisbon on November 14 at 07:35.\n\n'
          'Seat 14A · Gate closes 20 minutes before departure. Your boarding pass is attached.',
    ),
    Mail(
      id: 'm5',
      from: _june,
      to: [me],
      subject: 'Dinner on Saturday?',
      sent: now.subtract(const Duration(days: 1, hours: 2)),
      folder: Folder.inbox,
      unread: true,
      labels: [personal],
      body:
          'Are we still on for Saturday? I found a small place near the river that does a tasting '
          'menu. I can book for 8 if that works for you two.',
    ),
    Mail(
      id: 'm6',
      from: _tom,
      to: [me, _marco],
      subject: 'Billing flow: edge cases to review',
      sent: now.subtract(const Duration(days: 1, hours: 5)),
      folder: Folder.inbox,
      labels: [work],
      body:
          'Before we freeze the billing flow I want us to look at three cases: switching plans '
          'mid-cycle, failed renewals, and teams that downgrade below their seat count.\n\n'
          'I put mocks for each in the shared file. 20 minutes tomorrow?',
    ),
    Mail(
      id: 'm7',
      from: _figment,
      to: [me],
      subject: 'This week: type systems, quiet interfaces and more',
      sent: now.subtract(const Duration(days: 2)),
      folder: Folder.inbox,
      body:
          'Five reads for your week: why quiet interfaces age better, a field guide to variable '
          'fonts, and how three teams run design critique remotely.',
    ),
    Mail(
      id: 'm8',
      from: _sven,
      to: [me],
      subject: 'Print proofs ready for approval',
      sent: now.subtract(const Duration(days: 3)),
      folder: Folder.inbox,
      starred: true,
      labels: [work],
      attachments: [Attachment(name: 'proof-cover.png', size: '4.1 MB')],
      body:
          'The proofs for the annual report are ready. The cover stock came out a little warmer '
          'than the swatch, so have a look before we run the full batch.',
    ),
    Mail(
      id: 'm9',
      from: _hr,
      to: [me],
      subject: 'Open enrolment closes Friday',
      sent: now.subtract(const Duration(days: 4)),
      folder: Folder.inbox,
      body:
          'A reminder that open enrolment for next year’s benefits closes this Friday. Review your '
          'choices in the people portal.',
    ),
    Mail(
      id: 'm10',
      from: _mom,
      to: [me],
      subject: 'Photos from the weekend',
      sent: now.subtract(const Duration(days: 5)),
      folder: Folder.inbox,
      labels: [personal],
      attachments: [Attachment(name: 'lake-balaton.zip', size: '38 MB')],
      body: 'Here are the photos from the lake. Your father insists the blurry ones are art.',
    ),
    Mail(
      id: 'm11',
      from: _gallery,
      to: [me],
      subject: 'Invitation: Winter Light opening night',
      sent: now.subtract(const Duration(days: 6)),
      folder: Folder.inbox,
      body:
          'Join us for the opening of Winter Light on December 2 at 19:00. Drinks and a short talk '
          'from the curators. Reply to save your place.',
    ),
    Mail(
      id: 's1',
      from: me,
      to: [_nora],
      subject: 'Re: Q4 roadmap review',
      sent: now.subtract(const Duration(hours: 5)),
      folder: Folder.sent,
      labels: [work],
      body:
          'Thanks Nora, this looks good. I would move the export work up one sprint so it lands '
          'before the enterprise pilots start.',
    ),
    Mail(
      id: 's2',
      from: me,
      to: [_aisha],
      subject: 'Notes on discovery scope',
      sent: now.subtract(const Duration(days: 2, hours: 3)),
      folder: Folder.sent,
      body: 'Sharing my notes on the discovery phase. Happy to jump on a call if anything is unclear.',
    ),
    Mail(
      id: 'd1',
      from: me,
      to: [_marco],
      subject: 'Onboarding tour copy',
      sent: now.subtract(const Duration(hours: 2)),
      folder: Folder.drafts,
      body: 'Step 1: Welcome to Northfield. Let’s set up your first workspace…',
    ),
    Mail(
      id: 'a1',
      from: _ledger,
      to: [me],
      subject: 'Receipt for October',
      sent: now.subtract(const Duration(days: 9)),
      folder: Folder.archive,
      labels: [finance],
      body: 'Thanks for your payment of \$2,480.00. Your receipt is attached to your billing page.',
    ),
  ];

  static String time(DateTime value) {
    final difference = now.difference(value);
    final today = difference.inHours < 24 && value.day == now.day;
    if (today) return _spaced(DateFormat.jm().format(value));
    if (difference.inDays < 7) return DateFormat.E().format(value);
    return DateFormat.MMMd().format(value);
  }

  static String fullDate(DateTime value) => DateFormat('EEE, MMM d · h:mm a').format(value);

  static String _spaced(String value) => value.replaceAll('\u202F', ' ');
}
