import 'package:flutter/services.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:tally/app/finance_store.dart';
import 'package:tally/data/tally_data.dart';

Future<void> showSendMoney(BuildContext context) => _show(context, transfer: false);

Future<void> showTransfer(BuildContext context) => _show(context, transfer: true);

Future<void> _show(BuildContext context, {required bool transfer}) async {
  final message = await showDialog<String>(
    context: context,
    builder: (_) => _MoneyDialog(transfer: transfer),
  );
  if (message != null && context.mounted) {
    ToastManager.show(context, title: Text(message), color: ColorRoleToken.success);
  }
}

class _MoneyDialog extends StatefulWidget {
  const _MoneyDialog({required this.transfer});

  final bool transfer;

  @override
  State<_MoneyDialog> createState() => _MoneyDialogState();
}

class _MoneyDialogState extends State<_MoneyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  String _from = 'checking';
  String _to = 'savings';
  String _payee = TallyData.payees.first;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double? get _value => double.tryParse(_amount.text.replaceAll(',', ''));

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = _value!;
    final store = FinanceStore.instance;
    if (widget.transfer) {
      store.transfer(fromId: _from, toId: _to, amount: amount);
      Navigator.pop(context, 'Moved ${TallyData.money(amount)} to ${store.account(_to).name}');
    } else {
      store.send(to: _payee, amount: amount, fromId: _from);
      Navigator.pop(context, 'Sent ${TallyData.money(amount)} to $_payee');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = FinanceStore.instance;
    final cashAccounts = store.accounts.where((account) => account.kind != 'Credit').toList();
    SelectItem<String> item(String id) {
      final account = store.account(id);
      return SelectItem(value: id, label: '${account.name} · ${TallyData.money(account.balance)}');
    }

    return Dialog(
      title: Text(widget.transfer ? 'Move money' : 'Send money'),
      body: FormScope(
        formKey: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Select<String>(
              label: const Text('From'),
              value: _from,
              items: [for (final account in cashAccounts) item(account.id)],
              onChanged: (value) => setState(() => _from = value ?? _from),
            ),
            if (widget.transfer)
              Select<String>(
                label: const Text('To'),
                value: _to,
                items: [
                  for (final account in cashAccounts.where((account) => account.id != _from))
                    item(account.id),
                ],
                onChanged: (value) => setState(() => _to = value ?? _to),
              )
            else
              Select<String>(
                label: const Text('To'),
                value: _payee,
                items: [
                  for (final payee in TallyData.payees) SelectItem(value: payee, label: payee),
                ],
                onChanged: (value) => setState(() => _payee = value ?? _payee),
              ),
            Input(
              controller: _amount,
              autofocus: true,
              label: const Text('Amount'),
              placeholder: '0.00',
              prefix: const Text(r'$'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              validator: (_) {
                final amount = _value;
                if (amount == null || amount <= 0) return 'Enter an amount';
                final balance = store.account(_from).balance;
                return amount > balance ? 'That’s more than the account holds' : null;
              },
            ),
          ],
        ),
      ),
      footer: DialogActions(
        children: [
          Button.ghost(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          Button.primary(onPressed: _submit, child: Text(widget.transfer ? 'Move money' : 'Send')),
        ],
      ),
    );
  }
}
