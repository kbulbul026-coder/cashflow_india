import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n_keys.dart';
import '../../../../core/utils/inr_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/game_state.dart';

class BookkeepingDialog extends StatefulWidget {
  const BookkeepingDialog({
    super.key,
    required this.pending,
    required this.onVerify,
    required this.onRequestHint,
    required this.onConfirm,
    required this.onCancel,
  });

  final BookkeepingPending pending;
  final ValueChanged<int> onVerify;
  final VoidCallback onRequestHint;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  State<BookkeepingDialog> createState() => _BookkeepingDialogState();
}

class _BookkeepingDialogState extends State<BookkeepingDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitVerify() {
    final cleaned = _controller.text.replaceAll(',', '').trim();
    final parsed = int.tryParse(cleaned);
    if (parsed != null) {
      widget.onVerify(parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pending = widget.pending;
    final before = pending.beforePlayer;
    final after = pending.projectedPlayer;
    final titleKey = pending.dealCard?.titleKey ??
        pending.marketCard?.titleKey ??
        pending.doodadCard?.titleKey ??
        '';

    return AlertDialog(
      title: Text(l10n.bookkeepingTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (titleKey.isNotEmpty) ...[
              Text(
                resolveL10nKey(l10n, titleKey),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
            ],
            if (pending.loanAmount > 0) ...[
              Text(
                '${l10n.bankLoan}: +${formatInr(pending.loanAmount)} '
                '(${formatInr((pending.loanAmount * 0.1).round())}/mo)',
                style: TextStyle(color: Colors.deepOrange.shade700),
              ),
              const SizedBox(height: 8),
            ],
            _ComparisonTable(
              l10n: l10n,
              beforePassive: before.statement.passiveIncome,
              afterPassive: after.statement.passiveIncome,
              beforeExpenses: before.statement.totalExpenses,
              afterExpenses: after.statement.totalExpenses,
              beforeCash: before.cashOnHand,
              afterCash: after.cashOnHand,
              beforeAssets: before.balanceSheet.totalAssets,
              afterAssets: after.balanceSheet.totalAssets,
              beforeLiabilities: before.balanceSheet.totalLiabilities,
              afterLiabilities: after.balanceSheet.totalLiabilities,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.bookkeepingPrompt,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('bookkeeping_cashflow_input'),
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[-0-9,]')),
              ],
              decoration: InputDecoration(
                labelText: l10n.newMonthlyCashFlowInput,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('bookkeeping_verify_button'),
                    onPressed: _submitVerify,
                    child: Text(l10n.verifyButton),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: widget.onRequestHint,
                  child: Text(l10n.showHint),
                ),
              ],
            ),
            if (pending.showHint) ...[
              const SizedBox(height: 4),
              Text(
                '${l10n.hintLabel}: ${formatInr(after.statement.monthlyCashFlow)}',
                style: TextStyle(color: Colors.blue.shade700),
              ),
            ],
            if (pending.isVerified) ...[
              const SizedBox(height: 6),
              Text(
                l10n.bookkeepingCorrect,
                style: TextStyle(color: Colors.green.shade700),
              ),
            ] else if (pending.showError) ...[
              const SizedBox(height: 6),
              Text(
                l10n.bookkeepingIncorrect,
                style: TextStyle(color: Colors.red.shade700),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (pending.doodadCard == null)
          TextButton(
            onPressed: widget.onCancel,
            child: Text(l10n.passDeal),
          ),
        FilledButton(
          key: const Key('bookkeeping_confirm_button'),
          onPressed: pending.isVerified ? widget.onConfirm : null,
          child: Text(l10n.confirmDeal),
        ),
      ],
    );
  }
}

class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({
    required this.l10n,
    required this.beforePassive,
    required this.afterPassive,
    required this.beforeExpenses,
    required this.afterExpenses,
    required this.beforeCash,
    required this.afterCash,
    required this.beforeAssets,
    required this.afterAssets,
    required this.beforeLiabilities,
    required this.afterLiabilities,
  });

  final AppLocalizations l10n;
  final int beforePassive;
  final int afterPassive;
  final int beforeExpenses;
  final int afterExpenses;
  final int beforeCash;
  final int afterCash;
  final int beforeAssets;
  final int afterAssets;
  final int beforeLiabilities;
  final int afterLiabilities;

  @override
  Widget build(BuildContext context) {
    final headerStyle = Theme.of(context)
        .textTheme
        .labelSmall
        ?.copyWith(fontWeight: FontWeight.bold);
    return Table(
      columnWidths: const <int, TableColumnWidth>{
        0: FlexColumnWidth(1.4),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
      },
      children: [
        TableRow(
          children: [
            const SizedBox.shrink(),
            Text(l10n.currentLabel, style: headerStyle),
            Text(l10n.projectedLabel, style: headerStyle),
          ],
        ),
        _row(l10n.passiveIncome, beforePassive, afterPassive),
        _row(l10n.totalExpenses, beforeExpenses, afterExpenses),
        _row(l10n.cashOnHand, beforeCash, afterCash),
        _row(l10n.assets, beforeAssets, afterAssets),
        _row(l10n.liabilities, beforeLiabilities, afterLiabilities),
      ],
    );
  }

  TableRow _row(String label, int before, int after) {
    final changed = before != after;
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Text(formatInr(before), style: const TextStyle(fontSize: 12)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Text(
            formatInr(after),
            style: TextStyle(
              fontSize: 12,
              fontWeight: changed ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
