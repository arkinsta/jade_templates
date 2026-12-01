import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/data/harbor_data.dart';
import 'package:harbor/ui/widgets/page.dart';

class ContactsView extends StatefulWidget {
  const ContactsView({super.key});

  @override
  State<ContactsView> createState() => _ContactsViewState();
}

class _ContactsViewState extends State<ContactsView> {
  String _query = '';
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    final query = _query.trim().toLowerCase();
    final contacts = HarborData.contacts.where((contact) {
      return query.isEmpty ||
          contact.name.toLowerCase().contains(query) ||
          contact.account.name.toLowerCase().contains(query) ||
          contact.title.toLowerCase().contains(query);
    }).toList()..sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
    final allSelected = contacts.isNotEmpty && contacts.every((c) => _selected.contains(c.email));

    void copy(String email) {
      Clipboard.setData(ClipboardData(text: email));
      ToastManager.show(context, title: Text('Copied $email'));
    }

    return CrmPage(
      title: 'Contacts',
      subtitle:
          '${HarborData.contacts.length} people across ${HarborData.accounts.length} accounts.',
      actions: [
        if (_selected.isNotEmpty)
          Button.secondary(
            size: ButtonSize.sm,
            onPressed: () {
              ToastManager.show(
                context,
                title: Text(
                  'Email drafted to ${_selected.length} ${_selected.length == 1 ? 'person' : 'people'}',
                ),
              );
              setState(_selected.clear);
            },
            leading: const HugeIcon(icon: HugeIcons.strokeRoundedMail01),
            child: Text('Email ${_selected.length}'),
          ),
      ],
      children: [
        SizedBox(
          width: isMobile ? double.infinity : 320,
          child: SearchField(
            size: SizeToken.sm,
            placeholder: 'Search people, titles or accounts',
            onQueryChanged: (value) => setState(() => _query = value),
          ),
        ),
        const SizedBox(height: 14),
        if (contacts.isEmpty)
          EmptyState(
            leading: HugeIcon(
              icon: HugeIcons.strokeRoundedUserSearch01,
              size: 28,
              color: colors.muted,
            ),
            title: const Text('No contacts found'),
            description: const Text('Try a different search.'),
          )
        else if (isMobile)
          Surface(
            color: colors.surface,
            radius: RadiusToken.r2xl,
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                for (final contact in contacts)
                  ListTile(
                    radius: RadiusToken.xl,
                    padding: const EdgeInsets.all(10),
                    leading: Avatar(name: contact.name, size: SizeToken.sm),
                    title: Text(contact.name),
                    subtitle: Text('${contact.title} · ${contact.account.name}'),
                    trailing: JadeText(
                      HarborData.relative(contact.lastActivity),
                      style: context.text.xs.copyWith(color: colors.muted),
                    ),
                    onTap: () => copy(contact.email),
                  ),
              ],
            ),
          )
        else
          AppTable(
            cellPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            columns: [
              TableColumn(
                width: 48,
                title: Checkbox(
                  isSelected: allSelected,
                  isIndeterminate: _selected.isNotEmpty && !allSelected,
                  onChanged: (value) => setState(() {
                    for (final contact in contacts) {
                      value ? _selected.add(contact.email) : _selected.remove(contact.email);
                    }
                  }),
                ),
              ),
              const TableColumn(title: Text('Name')),
              const TableColumn(title: Text('Title'), width: 200),
              const TableColumn(title: Text('Account'), width: 200),
              const TableColumn(title: Text('Last activity'), width: 130),
              const TableColumn(title: SizedBox.shrink(), width: 56),
            ],
            rows: [
              for (final contact in contacts)
                TableRowData(
                  isSelected: _selected.contains(contact.email),
                  onTap: () => setState(
                    () => _selected.contains(contact.email)
                        ? _selected.remove(contact.email)
                        : _selected.add(contact.email),
                  ),
                  cells: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Checkbox(
                        isSelected: _selected.contains(contact.email),
                        onChanged: (value) => setState(
                          () => value
                              ? _selected.add(contact.email)
                              : _selected.remove(contact.email),
                        ),
                      ),
                    ),
                    Row(
                      spacing: 10,
                      children: [
                        Avatar(name: contact.name, size: SizeToken.xs),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              JadeText(contact.name, style: context.text.sm),
                              JadeText(
                                contact.email,
                                style: context.text.xs.copyWith(color: colors.muted),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    JadeText(contact.title, style: context.text.sm.copyWith(color: colors.muted)),
                    Row(
                      spacing: 8,
                      children: [
                        AccountMark(name: contact.account.name, size: 22),
                        Flexible(
                          child: JadeText(
                            contact.account.name,
                            style: context.text.sm,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                    JadeText(
                      HarborData.relative(contact.lastActivity),
                      style: context.text.sm.copyWith(color: colors.muted),
                    ),
                    IconButton(
                      variant: ButtonVariant.ghost,
                      size: ButtonSize.sm,
                      semanticLabel: 'Copy ${contact.email}',
                      onPressed: () => copy(contact.email),
                      icon: const HugeIcon(icon: HugeIcons.strokeRoundedCopy01),
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}
