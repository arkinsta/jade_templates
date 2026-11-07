import 'package:jade_ui/jade_ui.dart';

enum Stage {
  lead('Lead'),
  qualified('Qualified'),
  demo('Demo'),
  proposal('Proposal'),
  won('Won');

  const Stage(this.label);

  final String label;
}

enum Health {
  onTrack('On track', ColorRoleToken.success),
  atRisk('At risk', ColorRoleToken.warning),
  stalled('Stalled', ColorRoleToken.danger);

  const Health(this.label, this.color);

  final String label;
  final ColorRoleToken color;
}

class Account {
  const Account({
    required this.name,
    required this.industry,
    required this.city,
    required this.owner,
    required this.employees,
  });

  final String name;
  final String industry;
  final String city;
  final String owner;
  final int employees;
}

class Contact {
  const Contact({
    required this.name,
    required this.title,
    required this.account,
    required this.email,
    required this.lastActivity,
  });

  final String name;
  final String title;
  final Account account;
  final String email;
  final DateTime lastActivity;
}

class Activity {
  const Activity({required this.title, required this.when, this.color = ColorRoleToken.default_});

  final String title;
  final DateTime when;
  final ColorRoleToken color;
}

class Deal {
  const Deal({
    required this.id,
    required this.title,
    required this.account,
    required this.owner,
    required this.amount,
    required this.stage,
    required this.closeDate,
    required this.health,
    this.activities = const [],
  });

  final String id;
  final String title;
  final Account account;
  final String owner;
  final double amount;
  final Stage stage;
  final DateTime closeDate;
  final Health health;
  final List<Activity> activities;

  Deal copyWith({Stage? stage, double? amount, Health? health, List<Activity>? activities}) {
    return Deal(
      id: id,
      title: title,
      account: account,
      owner: owner,
      amount: amount ?? this.amount,
      stage: stage ?? this.stage,
      closeDate: closeDate,
      health: health ?? this.health,
      activities: activities ?? this.activities,
    );
  }
}

class CrmTask {
  const CrmTask({
    required this.id,
    required this.title,
    required this.due,
    required this.account,
    this.done = false,
  });

  final String id;
  final String title;
  final DateTime due;
  final Account account;
  final bool done;

  CrmTask copyWith({bool? done}) {
    return CrmTask(id: id, title: title, due: due, account: account, done: done ?? this.done);
  }
}

class SeriesPoint {
  const SeriesPoint(this.label, this.value, [this.previous = 0]);

  final String label;
  final double value;
  final double previous;
}

class Share {
  const Share(this.label, this.value);

  final String label;
  final double value;
}
