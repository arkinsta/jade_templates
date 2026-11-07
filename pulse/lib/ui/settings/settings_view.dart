import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:pulse/app/settings.dart';
import 'package:pulse/data/pulse_data.dart';
import 'package:pulse/models/pulse_models.dart';
import 'package:pulse/ui/widgets/page_frame.dart';
import 'package:pulse/ui/widgets/panel.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _formKey = GlobalKey<FormState>();
  final List<TeamMember> _team = List.of(PulseData.team);
  final Map<String, bool> _notifications = {
    'New orders': true,
    'Low stock alerts': true,
    'Weekly report': true,
    'Product updates': false,
  };
  String _currency = 'USD';
  String _timezone = 'Europe/London';

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ToastManager.show(context, title: const Text('Settings saved'), color: ColorRoleToken.success);
  }

  Future<void> _invite() async {
    final member = await showDialog<TeamMember>(
      context: context,
      builder: (context) => const _InviteDialog(),
    );
    if (member == null || !mounted) return;
    setState(() => _team.add(member));
    ToastManager.show(context, title: Text('Invite sent to ${member.email}'));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final settings = Settings.instance;
    return PageFrame(
      title: 'Settings',
      subtitle: 'Manage your store, team and preferences.',
      actions: [
        Button.primary(size: ButtonSize.sm, onPressed: _save, child: const Text('Save changes')),
      ],
      children: [
        Grid(
          children: [
            Col(
              span: 12,
              lg: 7,
              child: Column(
                spacing: 16,
                children: [
                  Panel(
                    title: 'Store details',
                    subtitle: 'Shown on invoices and customer emails.',
                    child: FormScope(
                      formKey: _formKey,
                      child: Grid(
                        runSpacing: 14,
                        children: [
                          Col(
                            span: 12,
                            md: 6,
                            child: Input(
                              initialValue: PulseData.workspace,
                              label: const Text('Store name'),
                              validator: (value) =>
                                  (value ?? '').trim().isEmpty ? 'Enter a store name' : null,
                            ),
                          ),
                          Col(
                            span: 12,
                            md: 6,
                            child: Input(
                              initialValue: 'hello@lumio.shop',
                              label: const Text('Support email'),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) =>
                                  (value ?? '').contains('@') ? null : 'Enter a valid email',
                            ),
                          ),
                          Col(
                            span: 12,
                            md: 6,
                            child: Select<String>(
                              label: const Text('Currency'),
                              value: _currency,
                              items: const [
                                SelectItem(value: 'USD', label: 'US Dollar (USD)'),
                                SelectItem(value: 'EUR', label: 'Euro (EUR)'),
                                SelectItem(value: 'GBP', label: 'British Pound (GBP)'),
                              ],
                              onChanged: (value) => setState(() => _currency = value ?? _currency),
                            ),
                          ),
                          Col(
                            span: 12,
                            md: 6,
                            child: Select<String>(
                              label: const Text('Time zone'),
                              value: _timezone,
                              items: const [
                                SelectItem(value: 'Europe/London', label: 'London (GMT)'),
                                SelectItem(value: 'America/New_York', label: 'New York (EST)'),
                                SelectItem(value: 'Africa/Accra', label: 'Accra (GMT)'),
                                SelectItem(value: 'Asia/Tokyo', label: 'Tokyo (JST)'),
                              ],
                              onChanged: (value) => setState(() => _timezone = value ?? _timezone),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Panel(
                    title: 'Team',
                    subtitle: '${_team.length} members',
                    trailing: Button.secondary(
                      size: ButtonSize.sm,
                      onPressed: _invite,
                      leading: const HugeIcon(icon: HugeIcons.strokeRoundedUserAdd01),
                      child: const Text('Invite'),
                    ),
                    child: Column(
                      children: [
                        for (final (i, member) in _team.indexed) ...[
                          if (i > 0) const Separator(),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: User(
                              avatarName: member.name,
                              name: Text(member.name),
                              description: Text(member.email),
                              trailing: member.role == 'Owner'
                                  ? const Chip(size: SizeToken.sm, label: Text('Owner'))
                                  : Dropdown(
                                      placement: PlacementToken.bottomRight,
                                      trigger: Button.ghost(
                                        size: ButtonSize.sm,
                                        onPressed: null,
                                        trailing: const ChevronDownIcon(),
                                        child: Text(member.role),
                                      ),
                                      items: [
                                        for (final role in ['Admin', 'Analyst', 'Support'])
                                          DropdownItem(
                                            label: Text(role),
                                            onTap: () => setState(
                                              () => _team[i] = TeamMember(
                                                name: member.name,
                                                email: member.email,
                                                role: role,
                                              ),
                                            ),
                                          ),
                                        const DropdownSeparator(),
                                        DropdownItem(
                                          label: const Text('Remove from team'),
                                          variant: DropdownItemVariant.danger,
                                          onTap: () => setState(() => _team.removeAt(i)),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Col(
              span: 12,
              lg: 5,
              child: Column(
                spacing: 16,
                children: [
                  Panel(
                    title: 'Appearance',
                    subtitle: 'Applies to this device.',
                    child: ListenableBuilder(
                      listenable: settings,
                      builder: (context, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 18,
                        children: [
                          ToggleButtonGroup(
                            fullWidth: true,
                            selectedValue: settings.themeMode,
                            onChanged: (value) {
                              if (value is ThemeMode) settings.themeMode = value;
                            },
                            children: const [
                              ToggleButton(value: ThemeMode.light, child: Text('Light')),
                              ToggleButton(value: ThemeMode.dark, child: Text('Dark')),
                              ToggleButton(value: ThemeMode.system, child: Text('System')),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10,
                            children: [
                              JadeText(
                                'Accent',
                                style: context.text.sm.copyWith(color: colors.muted),
                              ),
                              ColorSwatchPicker(
                                colors: Settings.accents,
                                value: settings.accent,
                                onChanged: (color) => settings.accent = color,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Panel(
                    title: 'Notifications',
                    subtitle: 'Emails sent to ${PulseData.userEmail}',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 16,
                      children: [
                        for (final entry in _notifications.entries)
                          Switch(
                            label: Text(entry.key),
                            isSelected: entry.value,
                            onChanged: (value) => setState(() => _notifications[entry.key] = value),
                          ),
                      ],
                    ),
                  ),
                  Panel(
                    title: 'Danger zone',
                    child: Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: JadeText(
                            'Close the store and remove all of its data.',
                            style: context.text.sm.copyWith(color: colors.muted),
                          ),
                        ),
                        Button.dangerSoft(
                          size: ButtonSize.sm,
                          onPressed: () => ToastManager.show(
                            context,
                            title: const Text('This is a demo, so nothing was deleted'),
                          ),
                          child: const Text('Close store'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InviteDialog extends StatefulWidget {
  const _InviteDialog();

  @override
  State<_InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends State<_InviteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  String _role = 'Analyst';

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final email = _email.text.trim();
    final name = email.split('@').first;
    Navigator.pop(
      context,
      TeamMember(name: '${name[0].toUpperCase()}${name.substring(1)}', email: email, role: _role),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      title: const Text('Invite a teammate'),
      body: FormScope(
        formKey: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Input(
              controller: _email,
              autofocus: true,
              label: const Text('Email'),
              placeholder: 'name@company.com',
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final text = (value ?? '').trim();
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)
                    ? null
                    : 'Enter a valid email';
              },
            ),
            Select<String>(
              label: const Text('Role'),
              value: _role,
              items: const [
                SelectItem(value: 'Admin', label: 'Admin'),
                SelectItem(value: 'Analyst', label: 'Analyst'),
                SelectItem(value: 'Support', label: 'Support'),
              ],
              onChanged: (value) => setState(() => _role = value ?? _role),
            ),
          ],
        ),
      ),
      footer: DialogActions(
        children: [
          Button.ghost(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          Button.primary(onPressed: _send, child: const Text('Send invite')),
        ],
      ),
    );
  }
}
