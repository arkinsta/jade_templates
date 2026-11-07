import 'package:intl/intl.dart';

import 'package:muse/models/chat_models.dart';

abstract final class MuseData {
  static const userName = 'Kofi Mensah';
  static const userEmail = 'kofi@harbourline.co';

  static final DateTime now = DateTime(2026, 11, 6, 14, 5);

  static const models = ['Muse 2 Pro', 'Muse 2', 'Muse 2 Mini'];

  static const suggestions = [
    ('Chart our sign-ups by month', 'See the trend for the last half year'),
    ('Plan a 3-day trip to Kyoto', 'With a calm pace and local food'),
    ('Rewrite this intro to be shorter', 'Keep the tone friendly'),
    ('Compare three note-taking apps', 'As a table with pricing'),
  ];

  static final conversations = <Conversation>[
    Conversation(
      id: 'c1',
      title: 'Q3 sign-ups review',
      updated: now.subtract(const Duration(minutes: 12)),
      messages: const [
        Message(
          id: 'c1-1',
          role: Role.user,
          parts: [
            TextPart(
              'Chart our sign-ups by month for the last six months and tell me what stands out.',
            ),
          ],
        ),
        Message(
          id: 'c1-2',
          role: Role.assistant,
          parts: [
            ToolPart(
              title: 'Queried 2 sources',
              steps: ['Read sign_ups from the analytics warehouse', 'Grouped 18,422 rows by month'],
            ),
            TextPart(
              'Sign-ups grew 38% between May and October. Two things stand out:\n\n'
              '- August jumped 21% after the referral programme launched.\n'
              '- September dipped slightly, which lines up with the pricing page test.',
            ),
            ChartPart(
              title: 'Monthly sign-ups',
              caption: 'May to October 2026',
              bars: [
                ('May', 2410),
                ('Jun', 2620),
                ('Jul', 2780),
                ('Aug', 3360),
                ('Sep', 3210),
                ('Oct', 3330),
              ],
            ),
            SourcesPart([
              ('Analytics warehouse', 'sign_ups table'),
              ('Growth notes', 'Referral launch, Aug 4'),
              ('Experiments', 'Pricing page test B'),
            ]),
          ],
        ),
        Message(id: 'c1-3', role: Role.user, parts: [TextPart('Which channels drove August?')]),
        Message(
          id: 'c1-4',
          role: Role.assistant,
          parts: [
            TextPart('Referrals did most of the work in August. Here’s the split by channel:'),
            TablePart(
              columns: ['Channel', 'Sign-ups', 'Change'],
              rows: [
                ['Referral', '1,184', '+64%'],
                ['Organic search', '1,021', '+6%'],
                ['Paid social', '692', '−3%'],
                ['Direct', '463', '+2%'],
              ],
            ),
            TextPart('If you want, I can draft a short summary for the growth channel.'),
          ],
        ),
      ],
    ),
    Conversation(
      id: 'c2',
      title: 'Weekend in Lisbon',
      updated: now.subtract(const Duration(hours: 3)),
      messages: const [
        Message(
          id: 'c2-1',
          role: Role.user,
          parts: [TextPart('Plan a relaxed weekend in Lisbon.')],
        ),
        Message(
          id: 'c2-2',
          role: Role.assistant,
          parts: [
            TextPart(
              '**Saturday**\n\n- Morning coffee in Príncipe Real\n- Tram 28 to Alfama, lunch at a tasca\n'
              '- Sunset at Miradouro da Senhora do Monte\n\n**Sunday**\n\n- Belém pastries early, before the queue\n'
              '- MAAT and a walk along the river\n- Dinner in Cais do Sodré',
            ),
          ],
        ),
      ],
    ),
    Conversation(
      id: 'c3',
      title: 'Onboarding email draft',
      updated: now.subtract(const Duration(days: 1, hours: 2)),
      messages: const [
        Message(
          id: 'c3-1',
          role: Role.user,
          parts: [TextPart('Write a short welcome email for new customers.')],
        ),
        Message(
          id: 'c3-2',
          role: Role.assistant,
          parts: [
            TextPart(
              'Subject: Welcome aboard\n\nHi there,\n\nThanks for joining Harbourline. Your workspace is ready, '
              'and the quickest way to start is to invite one teammate and import a project.\n\n'
              'Reply to this email any time, a real person reads every message.\n\nThe Harbourline team',
            ),
          ],
        ),
      ],
    ),
    Conversation(
      id: 'c4',
      title: 'Hiring plan for design',
      updated: now.subtract(const Duration(days: 3)),
      messages: const [
        Message(
          id: 'c4-1',
          role: Role.user,
          parts: [TextPart('Outline a hiring plan for two product designers.')],
        ),
        Message(
          id: 'c4-2',
          role: Role.assistant,
          parts: [
            TextPart(
              '1. Week 1: agree on the role scorecard and portfolio criteria.\n'
              '2. Weeks 2–3: source through referrals and two communities.\n'
              '3. Weeks 4–5: portfolio review, then a paid one-day exercise.\n'
              '4. Week 6: final interviews and offers.',
            ),
          ],
        ),
      ],
    ),
    Conversation(
      id: 'c5',
      title: 'Explain vector search',
      updated: now.subtract(const Duration(days: 9)),
      messages: const [
        Message(
          id: 'c5-1',
          role: Role.user,
          parts: [TextPart('Explain vector search like I’m new to it.')],
        ),
        Message(
          id: 'c5-2',
          role: Role.assistant,
          parts: [
            TextPart(
              'Vector search turns text into lists of numbers that capture meaning. Similar ideas end up close '
              'together, so you can find “cosy cabin” when someone searches for “warm hut”.',
            ),
          ],
        ),
      ],
    ),
  ];

  static String section(DateTime value) {
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(value.year, value.month, value.day)).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7) return 'Previous 7 days';
    return 'Older';
  }

  static String updated(DateTime value) {
    final difference = now.difference(value);
    if (difference.inMinutes < 1) return 'Updated just now';
    if (difference.inMinutes < 60) return 'Updated ${difference.inMinutes} min ago';
    if (difference.inHours < 24) return 'Updated ${difference.inHours}h ago';
    return 'Updated ${DateFormat.MMMd().format(value)}';
  }

  static List<Part> replyFor(String prompt) {
    final text = prompt.toLowerCase();
    if (text.contains('chart') || text.contains('sign-up') || text.contains('revenue')) {
      return const [
        ToolPart(
          title: 'Queried 1 source',
          steps: ['Read monthly totals from the analytics warehouse'],
        ),
        TextPart(
          'Here’s the last six months. The trend is up and to the right, with the biggest jump in August.',
        ),
        ChartPart(
          title: 'Monthly totals',
          caption: 'May to October 2026',
          bars: [
            ('May', 2410),
            ('Jun', 2620),
            ('Jul', 2780),
            ('Aug', 3360),
            ('Sep', 3210),
            ('Oct', 3330),
          ],
        ),
      ];
    }
    if (text.contains('compare') || text.contains('table')) {
      return const [
        TextPart('Here’s a side-by-side comparison:'),
        TablePart(
          columns: ['App', 'Best for', 'Price'],
          rows: [
            ['Inkwell', 'Long-form writing', '\$8 / mo'],
            ['Stackpad', 'Linked notes', 'Free'],
            ['Briefly', 'Meeting notes', '\$5 / mo'],
          ],
        ),
        TextPart('If you mostly take meeting notes, Briefly is the simplest place to start.'),
      ];
    }
    if (text.contains('trip') || text.contains('plan')) {
      return const [
        TextPart(
          'Day 1: arrive, settle in and take an easy evening walk.\n\n'
          'Day 2: a slow morning, one museum, and a long lunch somewhere local.\n\n'
          'Day 3: a short hike or park, then an early dinner before heading home.\n\n'
          'Want me to add places to stay and rough costs?',
        ),
      ];
    }
    return [
      TextPart(
        'Good question. Here’s a short take on “${prompt.trim()}”:\n\n'
        '- Start with the outcome you want and work backwards.\n'
        '- Keep the first version small so you can test it quickly.\n'
        '- Write down what you learn, then decide the next step.\n\n'
        'This is a demo, so replies are pre-written, but every control here is real Jade UI.',
      ),
    ];
  }
}
