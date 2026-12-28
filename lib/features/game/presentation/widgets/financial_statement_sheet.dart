import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/l10n_keys.dart';
import '../../../../core/utils/inr_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/player.dart';

class FinancialStatementSheet extends StatelessWidget {
  const FinancialStatementSheet({
    super.key,
    required this.player,
    this.onRepayLoan,
    this.canRepayLoan = false,
  });

  final Player player;
  final VoidCallback? onRepayLoan;
  final bool canRepayLoan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statement = player.statement;
    final sheet = player.balanceSheet;

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.94,
        minChildSize: 0.45,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Color(player.colorValue),
                    radius: 12,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${player.isBot ? '${player.name} [${l10n.aiBadge}]' : player.name} — ${resolveL10nKey(l10n, player.professionTitleKey)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _Row(
                label: l10n.cashOnHand,
                value: formatInr(player.cashOnHand),
                bold: true,
              ),
              if (player.track == TrackType.fastTrack) ...[
                _Row(
                  label: l10n.fastTrackIncome,
                  value: formatInr(player.fastTrackTotalMonthlyIncome),
                ),
                _Row(
                  label: l10n.addedCashFlow,
                  value: formatInr(player.fastTrackAddedCashFlow),
                  bold: true,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.winGoalProgress,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const Divider(height: 24),
              Text(
                l10n.incomeStatement,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              _Row(label: l10n.salary, value: formatInr(statement.salary)),
              _Row(
                label: l10n.passiveIncome,
                value: formatInr(statement.passiveIncome),
              ),
              _Row(
                label: l10n.totalIncome,
                value: formatInr(statement.totalIncome),
                bold: true,
              ),
              const SizedBox(height: 8),
              _Row(label: l10n.taxes, value: formatInr(statement.taxes)),
              _Row(
                label: l10n.homeLoanEmi,
                value: formatInr(statement.homeLoanEmi),
              ),
              _Row(
                label: l10n.carLoanEmi,
                value: formatInr(statement.carLoanEmi),
              ),
              _Row(
                label: l10n.educationLoanEmi,
                value: formatInr(statement.educationLoanEmi),
              ),
              _Row(
                label: l10n.creditCardEmi,
                value: formatInr(statement.creditCardEmi),
              ),
              _Row(
                label: l10n.otherExpenses,
                value: formatInr(statement.otherExpenses),
              ),
              _Row(
                label: '${l10n.childExpenses} (${statement.childCount}/3)',
                value: formatInr(statement.childExpenses),
              ),
              _Row(
                label: l10n.bankLoanPayment,
                value: formatInr(statement.bankLoanPayment),
              ),
              _Row(
                label: l10n.totalExpenses,
                value: formatInr(statement.totalExpenses),
                bold: true,
              ),
              const Divider(),
              _Row(
                label: l10n.monthlyCashFlow,
                value: formatInr(statement.monthlyCashFlow),
                bold: true,
              ),
              if (statement.bankLoanPrincipal > 0 && canRepayLoan) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: player.cashOnHand >= 10000 ? onRepayLoan : null,
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(l10n.repayLoan),
                ),
              ],
              const Divider(height: 24),
              Text(
                l10n.balanceSheet,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(l10n.assets, style: Theme.of(context).textTheme.labelLarge),
              for (final asset in sheet.assets)
                _Row(
                  label: resolveL10nKey(l10n, asset.titleKey),
                  value:
                      '${formatInr(asset.cost)} (+${formatInr(asset.monthlyCashFlow)})',
                ),
              _Row(
                label: l10n.assets,
                value: formatInr(sheet.totalAssets),
                bold: true,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.liabilities,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              for (final liability in sheet.liabilities)
                _Row(
                  label: resolveL10nKey(l10n, liability.titleKey),
                  value: formatInr(liability.amount),
                ),
              _Row(
                label: l10n.liabilities,
                value: formatInr(sheet.totalLiabilities),
                bold: true,
              ),
              const Divider(),
              _Row(
                label: l10n.netWorth,
                value: formatInr(sheet.netWorth),
                bold: true,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Text(value, style: style),
        ],
      ),
    );
  }
}
