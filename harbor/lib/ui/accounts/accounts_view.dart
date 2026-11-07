import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/app/crm_store.dart';
import 'package:harbor/data/harbor_data.dart';
import 'package:harbor/models/crm_models.dart';
import 'package:harbor/ui/pipeline/deal_details.dart';
import 'package:harbor/ui/widgets/page.dart';

enum _Sort { name, pipeline, employees }

class AccountsView extends StatefulWidget {
  const AccountsView({super.key});

  @override
  State<AccountsView> createState() => _AccountsViewState();
}

class _AccountsViewState extends State<AccountsView> {
  String _query = '';
  String _industry = 'All industries';
  _Sort _sort = _Sort.pipeline;
  bool _ascending = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    final industries = [
      'All industries',
      ...{for (final a in HarborData.accounts) a.industry},
    ];
    return ListenableBuilder(
      listenable: CrmStore.instance,
      builder: (context, _) {
        final store = CrmStore.instance;
        double pipeline(Account account) => store
            .forAccount(account)
            .where((deal) => deal.stage != Stage.won)
            .fold(0, (sum, deal) => sum + deal.amount);
        final query = _query.trim().toLowerCase();
        final accounts = HarborData.accounts.where((account) {
          if (_industry != industries.first && account.industry != _industry) return false;
          return query.isEmpty ||
              account.name.toLowerCase().contains(query) ||
              account.city.toLowerCase().contains(query);
        }).toList();
        int compare(Account a, Account b) => switch (_sort) {
          _Sort.name => a.name.compareTo(b.name),
          _Sort.pipeline => pipeline(a).compareTo(pipeline(b)),
          _Sort.employees => a.employees.compareTo(b.employees),
        };
        accounts.sort((a, b) => _ascending ? compare(a, b) : compare(b, a));

        TableColumn sortable(String title, _Sort sort, {double? width}) => TableColumn(
          title: Text(title),
          width: width,
          sortable: true,
          isSorted: _sort == sort,
          isAscending: _ascending,
          onSort: () => setState(() {
            _ascending = _sort == sort ? !_ascending : sort == _Sort.name;
            _sort = sort;
          }),
        );

        return CrmPage(
          title: 'Accounts',
          subtitle: '${HarborData.accounts.length} companies you sell to.',
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : 280,
                  child: SearchField(
                    size: SizeToken.sm,
                    placeholder: 'Search accounts',
                    onQueryChanged: (value) => setState(() => _query = value),
                  ),
                ),
                SizedBox(
                  width: isMobile ? double.infinity : 200,
                  child: Select<String>(
                    size: SizeToken.sm,
                    value: _industry,
                    items: [for (final item in industries) SelectItem(value: item, label: item)],
                    onChanged: (value) => setState(() => _industry = value ?? industries.first),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (accounts.isEmpty)
              EmptyState(
                leading: HugeIcon(
                  icon: HugeIcons.strokeRoundedBuilding03,
                  size: 28,
                  color: colors.muted,
                ),
                title: const Text('No accounts match'),
                description: const Text('Try another name or industry.'),
              )
            else if (isMobile)
              Surface(
                color: colors.surface,
                radius: RadiusToken.r2xl,
                padding: const EdgeInsets.all(6),
                child: Column(
                  children: [
                    for (final account in accounts)
                      ListTile(
                        radius: RadiusToken.xl,
                        padding: const EdgeInsets.all(10),
                        leading: AccountMark(name: account.name),
                        title: Text(account.name),
                        subtitle: Text('${account.industry} · ${account.city}'),
                        trailing: JadeText(
                          HarborData.money(pipeline(account)),
                          style: context.text.sm,
                          tabularFigures: true,
                        ),
                        onTap: () => _showAccount(context, account),
                      ),
                  ],
                ),
              )
            else
              AppTable(
                cellPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                columns: [
                  sortable('Account', _Sort.name),
                  const TableColumn(title: Text('Industry'), width: 150),
                  const TableColumn(title: Text('Owner'), width: 180),
                  sortable('Employees', _Sort.employees, width: 130),
                  const TableColumn(title: Text('Open deals'), width: 110),
                  sortable('Pipeline', _Sort.pipeline, width: 120),
                ],
                rows: [
                  for (final account in accounts)
                    TableRowData(
                      onTap: () => _showAccount(context, account),
                      cells: [
                        Row(
                          spacing: 10,
                          children: [
                            AccountMark(name: account.name, size: 28),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  JadeText(account.name, style: context.text.sm),
                                  JadeText(
                                    account.city,
                                    style: context.text.xs.copyWith(color: colors.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        JadeText(
                          account.industry,
                          style: context.text.sm.copyWith(color: colors.muted),
                        ),
                        Row(
                          spacing: 8,
                          children: [
                            Avatar(name: account.owner, size: SizeToken.xs),
                            Flexible(
                              child: JadeText(account.owner, style: context.text.sm, maxLines: 1),
                            ),
                          ],
                        ),
                        JadeText(
                          NumberFormat.decimalPattern().format(account.employees),
                          style: context.text.sm,
                          tabularFigures: true,
                        ),
                        JadeText(
                          '${store.forAccount(account).where((deal) => deal.stage != Stage.won).length}',
                          style: context.text.sm,
                          tabularFigures: true,
                        ),
                        JadeText(
                          HarborData.money(pipeline(account)),
                          style: context.text.sm,
                          tabularFigures: true,
                        ),
                      ],
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  Future<void> _showAccount(BuildContext context, Account account) {
    Widget body(BuildContext context) {
      final colors = context.colors;
      final deals = CrmStore.instance.forAccount(account);
      final contacts = HarborData.contacts.where((contact) => contact.account.name == account.name);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 22,
        children: [
          Row(
            spacing: 12,
            children: [
              AccountMark(name: account.name, size: 44),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JadeText(account.name, style: context.text.lg, weight: FontWeight.w500),
                    JadeText(
                      '${account.industry} · ${account.city} · ${NumberFormat.compact().format(account.employees)} people',
                      style: context.text.xs.copyWith(color: colors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          JadeText('Deals', style: context.text.sm, weight: FontWeight.w500),
          if (deals.isEmpty)
            JadeText('No deals yet.', style: context.text.sm.copyWith(color: colors.muted))
          else
            for (final deal in deals)
              ListTile(
                radius: RadiusToken.xl,
                padding: const EdgeInsets.all(8),
                title: Text(deal.title),
                subtitle: Text('${deal.stage.label} · closes ${HarborData.date(deal.closeDate)}'),
                trailing: JadeText(HarborData.money(deal.amount), style: context.text.sm),
                onTap: () => showDealDetails(context, deal.id),
              ),
          JadeText('People', style: context.text.sm, weight: FontWeight.w500),
          for (final contact in contacts)
            User(
              avatarName: contact.name,
              name: Text(contact.name),
              description: Text(contact.title),
            ),
        ],
      );
    }

    if (context.breakpoint.isMobile) {
      return showBottomSheet<void>(
        context: context,
        builder: (sheet) => BottomSheet(body: SingleChildScrollView(child: body(sheet))),
      );
    }
    return showDrawer<void>(
      context: context,
      builder: (drawer) => Drawer(size: 440, body: SingleChildScrollView(child: body(drawer))),
    );
  }
}
