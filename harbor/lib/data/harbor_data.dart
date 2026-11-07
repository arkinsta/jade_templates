import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/models/crm_models.dart';

abstract final class HarborData {
  static const team = 'Harbor Sales';
  static const userName = 'Jordan Ellis';
  static const userEmail = 'jordan@harbor.app';

  static final DateTime today = DateTime(2026, 11, 6, 9, 30);

  static const owners = ['Jordan Ellis', 'Maya Chen', 'Leon Brooks', 'Priya Raman'];

  static const accounts = [
    Account(
      name: 'Fernwood Labs',
      industry: 'Biotech',
      city: 'Boston',
      owner: 'Maya Chen',
      employees: 420,
    ),
    Account(
      name: 'Quarry & Co',
      industry: 'Construction',
      city: 'Denver',
      owner: 'Leon Brooks',
      employees: 1300,
    ),
    Account(
      name: 'Aldermoor Health',
      industry: 'Healthcare',
      city: 'Leeds',
      owner: 'Jordan Ellis',
      employees: 2600,
    ),
    Account(
      name: 'Brightwell Logistics',
      industry: 'Logistics',
      city: 'Rotterdam',
      owner: 'Priya Raman',
      employees: 880,
    ),
    Account(
      name: 'Kestrel Systems',
      industry: 'Software',
      city: 'Austin',
      owner: 'Jordan Ellis',
      employees: 310,
    ),
    Account(
      name: 'Oakline Foods',
      industry: 'Retail',
      city: 'Toronto',
      owner: 'Maya Chen',
      employees: 5400,
    ),
    Account(
      name: 'Pinecrest Bank',
      industry: 'Finance',
      city: 'Charlotte',
      owner: 'Leon Brooks',
      employees: 3900,
    ),
    Account(
      name: 'Solace Energy',
      industry: 'Energy',
      city: 'Oslo',
      owner: 'Priya Raman',
      employees: 760,
    ),
    Account(
      name: 'Tidewater Media',
      industry: 'Media',
      city: 'Lisbon',
      owner: 'Maya Chen',
      employees: 190,
    ),
    Account(
      name: 'Verdant Farms',
      industry: 'Agriculture',
      city: 'Nairobi',
      owner: 'Jordan Ellis',
      employees: 640,
    ),
  ];

  static final contacts = _buildContacts();

  static final deals = _buildDeals();

  static final tasks = <CrmTask>[
    CrmTask(
      id: 't1',
      title: 'Send revised pricing to Aldermoor',
      due: today.subtract(const Duration(days: 2)),
      account: accounts[2],
    ),
    CrmTask(
      id: 't2',
      title: 'Follow up on security review',
      due: today.subtract(const Duration(days: 1)),
      account: accounts[6],
    ),
    CrmTask(id: 't3', title: 'Prep demo for Kestrel engineering', due: today, account: accounts[4]),
    CrmTask(
      id: 't4',
      title: 'Call Brightwell about rollout dates',
      due: today,
      account: accounts[3],
    ),
    CrmTask(
      id: 't5',
      title: 'Share case study with Oakline',
      due: today,
      account: accounts[5],
      done: true,
    ),
    CrmTask(
      id: 't6',
      title: 'Draft proposal for Solace pilot',
      due: today.add(const Duration(days: 1)),
      account: accounts[7],
    ),
    CrmTask(
      id: 't7',
      title: 'Book onsite with Quarry & Co',
      due: today.add(const Duration(days: 3)),
      account: accounts[1],
    ),
    CrmTask(
      id: 't8',
      title: 'Quarterly check-in with Fernwood',
      due: today.add(const Duration(days: 6)),
      account: accounts[0],
    ),
  ];

  static const createdClosed = [
    ('Sep 1', 4.0, 1.0),
    ('Sep 8', 3.0, 0.0),
    ('Sep 15', 2.0, 2.0),
    ('Sep 22', 5.0, 1.0),
    ('Sep 29', 3.0, 0.0),
    ('Oct 6', 2.0, 1.0),
    ('Oct 13', 4.0, 2.0),
    ('Oct 20', 3.0, 1.0),
    ('Oct 27', 6.0, 2.0),
    ('Nov 3', 4.0, 3.0),
  ];

  static String money(double value) {
    return NumberFormat.compactSimpleCurrency(
      name: 'USD',
      decimalDigits: value >= 1000000 ? 1 : 0,
    ).format(value);
  }

  static String fullMoney(double value) {
    return NumberFormat.simpleCurrency(name: 'USD', decimalDigits: 0).format(value);
  }

  static String date(DateTime value) => DateFormat.MMMd().format(value);

  static String relative(DateTime value) {
    final days = DateTime(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime(value.year, value.month, value.day)).inDays;
    if (days == 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days == -1) return 'Tomorrow';
    if (days > 1 && days < 7) return '${days}d ago';
    if (days < -1 && days > -7) return 'In ${-days}d';
    return date(value);
  }

  static List<Contact> _buildContacts() {
    const people = [
      ('Grace Liu', 'VP Operations'),
      ('Tom Becker', 'Head of IT'),
      ('Nadia Haddad', 'Procurement Lead'),
      ('Owen Price', 'CTO'),
      ('Ama Owusu', 'Director of Finance'),
      ('Felix Novak', 'Engineering Manager'),
      ('Sara Lindqvist', 'COO'),
      ('Diego Ramos', 'Product Lead'),
      ('Hana Sato', 'Marketing Director'),
      ('Kwame Boateng', 'Founder'),
      ('Lena Vogel', 'Security Lead'),
      ('Ravi Kapoor', 'Head of Data'),
    ];
    final random = math.Random(11);
    return [
      for (var i = 0; i < people.length; i++)
        Contact(
          name: people[i].$1,
          title: people[i].$2,
          account: accounts[i % accounts.length],
          email:
              '${people[i].$1.split(' ').first.toLowerCase()}@'
              '${accounts[i % accounts.length].name.split(' ').first.toLowerCase()}.com',
          lastActivity: today.subtract(
            Duration(days: random.nextInt(20), hours: random.nextInt(8)),
          ),
        ),
    ];
  }

  static List<Deal> _buildDeals() {
    const titles = [
      'Platform rollout',
      'Analytics add-on',
      'Team expansion',
      'Pilot programme',
      'Annual renewal',
      'Security package',
      'Data migration',
      'Regional launch',
      'Field app licences',
      'Support upgrade',
      'Enterprise tier',
      'Integration bundle',
      'Training package',
      'Multi-site deal',
    ];
    final random = math.Random(5);
    return [
      for (var i = 0; i < titles.length; i++)
        Deal(
          id: 'd$i',
          title: titles[i],
          account: accounts[(i * 3) % accounts.length],
          owner: owners[i % owners.length],
          amount: (40 + random.nextInt(560)) * 1000.0,
          stage: Stage.values[[0, 1, 1, 2, 2, 3, 3, 4, 0, 1, 2, 3, 4, 2][i]],
          closeDate: today.add(Duration(days: -5 + random.nextInt(70))),
          health: Health.values[[0, 0, 0, 1, 0, 2, 0, 0, 1, 0][i % 10]],
          activities: [
            Activity(
              title: 'Call with ${accounts[(i * 3) % accounts.length].name.split(' ').first}',
              when: today.subtract(Duration(days: 1 + i % 4)),
              color: ColorRoleToken.accent,
            ),
            Activity(
              title: 'Proposal shared',
              when: today.subtract(Duration(days: 6 + i % 5)),
            ),
            Activity(
              title: 'Deal created',
              when: today.subtract(Duration(days: 20 + i)),
            ),
          ],
        ),
    ];
  }
}
