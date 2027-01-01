import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/utils/inr_formatter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/finance_transaction.dart';
import '../bloc/tracker_bloc.dart';
import '../bloc/tracker_event.dart';
import '../bloc/tracker_state.dart';
import '../widgets/tracker_charts.dart';
import '../widgets/transaction_form_dialog.dart';

class DailyTrackerPage extends StatelessWidget {
  const DailyTrackerPage({super.key});

  Future<void> _openForm(
    BuildContext context, {
    FinanceTransaction? existing,
  }) async {
    final bloc = context.read<TrackerBloc>();
    final result = await showDialog<TransactionFormResult>(
      context: context,
      builder: (_) => TransactionFormDialog(existing: existing),
    );
    if (result == null) return;
    if (existing == null) {
      bloc.add(
        TrackerTransactionAdded(
          title: result.title,
          amount: result.amount,
          category: result.category,
          date: result.date,
          notes: result.notes,
        ),
      );
    } else {
      bloc.add(
        TrackerTransactionUpdated(
          existing.copyWith(
            title: result.title,
            amount: result.amount,
            category: result.category,
            date: result.date,
            notes: result.notes,
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    FinanceTransaction tx,
  ) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<TrackerBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.trackerDeleteTitle),
        content: Text(l10n.trackerDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('tx_confirm_delete_button'),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(l10n.trackerDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      bloc.add(TrackerTransactionDeleted(tx.id));
    }
  }

  Future<void> _pickDateFilter(BuildContext context, DateTime? current) async {
    final bloc = context.read<TrackerBloc>();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      bloc.add(TrackerDateFilterChanged(picked));
    }
  }

  Future<void> _pickMonthFilter(BuildContext context, DateTime? current) async {
    final bloc = context.read<TrackerBloc>();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      bloc.add(TrackerMonthFilterChanged(DateTime(picked.year, picked.month)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<TrackerBloc>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dailyTrackerTitle),
        actions: [
          TextButton(
            key: const Key('tracker_language_toggle_button'),
            onPressed: () => context.read<LocaleCubit>().toggleLocale(),
            child: Text(l10n.switchLanguage),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_transaction_fab'),
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.trackerAddShort),
      ),
      body: BlocBuilder<TrackerBloc, TrackerState>(
        builder: (context, state) {
          final summary = state.summary;
          final items = state.filteredTransactions;

          return ListView(
            key: const Key('daily_tracker_list'),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 92),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      label: l10n.totalIncome,
                      value: formatInr(summary.totalIncome),
                      color: Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      label: l10n.totalExpenses,
                      value: formatInr(summary.expenses),
                      color: Colors.red.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      label: l10n.trackerCurrentBalance,
                      value: formatInr(summary.currentBalance),
                      color: summary.currentBalance >= 0
                          ? Colors.teal.shade800
                          : Colors.red.shade800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryCard(
                      label: l10n.trackerPassiveIncome,
                      value: formatInr(summary.passiveIncome),
                      color: Colors.indigo.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TrackerChartsCard(summary: summary),
              const SizedBox(height: 10),
              TextField(
                key: const Key('tracker_search_input'),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.trackerSearchHint,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (q) => bloc.add(TrackerSearchChanged(q)),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: Text(l10n.trackerAllCategories),
                      selected: state.selectedCategory == null,
                      onSelected: (_) =>
                          bloc.add(const TrackerCategoryFilterChanged(null)),
                    ),
                    const SizedBox(width: 6),
                    for (final cat in TransactionCategory.values) ...[
                      FilterChip(
                        label: Text(_categoryLabel(l10n, cat)),
                        selected: state.selectedCategory == cat,
                        onSelected: (selected) => bloc.add(
                          TrackerCategoryFilterChanged(selected ? cat : null),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    onPressed: () =>
                        _pickDateFilter(context, state.selectedDate),
                    icon: const Icon(Icons.today, size: 16),
                    label: Text(
                      state.selectedDate == null
                          ? l10n.trackerFilterDate
                          : DateFormat.yMMMd().format(state.selectedDate!),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        _pickMonthFilter(context, state.selectedMonth),
                    icon: const Icon(Icons.date_range, size: 16),
                    label: Text(
                      state.selectedMonth == null
                          ? l10n.trackerFilterMonth
                          : DateFormat.yMMM().format(state.selectedMonth!),
                    ),
                  ),
                  if (state.hasActiveFilters)
                    TextButton(
                      onPressed: () => bloc.add(const TrackerFiltersCleared()),
                      child: Text(l10n.trackerClearFilters),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    l10n.trackerEmptyList,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              else
                for (final tx in items)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            _categoryColor(tx.category).withValues(alpha: 0.16),
                        child: Icon(
                          _categoryIcon(tx.category),
                          color: _categoryColor(tx.category),
                          size: 20,
                        ),
                      ),
                      title: Text(tx.title),
                      subtitle: Text(
                        '${_categoryLabel(l10n, tx.category)} • ${DateFormat.yMMMd().format(tx.date)}'
                        '${tx.notes.isEmpty ? '' : '\n${tx.notes}'}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            formatInr(tx.amount),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _categoryColor(tx.category),
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.trackerEditTransaction,
                            onPressed: () => _openForm(context, existing: tx),
                            icon: const Icon(Icons.edit_outlined, size: 20),
                          ),
                          IconButton(
                            tooltip: l10n.trackerDelete,
                            onPressed: () => _confirmDelete(context, tx),
                            icon: const Icon(Icons.delete_outline, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  String _categoryLabel(AppLocalizations l10n, TransactionCategory cat) {
    return switch (cat) {
      TransactionCategory.earnedIncome => l10n.trackerEarnedIncome,
      TransactionCategory.passiveIncome => l10n.trackerPassiveIncome,
      TransactionCategory.expense => l10n.trackerExpenses,
      TransactionCategory.assetPurchase => l10n.trackerAssetPurchase,
    };
  }

  Color _categoryColor(TransactionCategory cat) {
    return switch (cat) {
      TransactionCategory.earnedIncome => Colors.blue.shade700,
      TransactionCategory.passiveIncome => Colors.green.shade700,
      TransactionCategory.expense => Colors.red.shade600,
      TransactionCategory.assetPurchase => Colors.amber.shade800,
    };
  }

  IconData _categoryIcon(TransactionCategory cat) {
    return switch (cat) {
      TransactionCategory.earnedIncome => Icons.work_outline,
      TransactionCategory.passiveIncome => Icons.trending_up,
      TransactionCategory.expense => Icons.shopping_bag_outlined,
      TransactionCategory.assetPurchase => Icons.account_balance_outlined,
    };
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
