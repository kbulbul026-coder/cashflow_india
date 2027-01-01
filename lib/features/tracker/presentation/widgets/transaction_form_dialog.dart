import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/finance_transaction.dart';

class TransactionFormResult {
  const TransactionFormResult({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.notes,
  });

  final String title;
  final int amount;
  final TransactionCategory category;
  final DateTime date;
  final String notes;
}

class TransactionFormDialog extends StatefulWidget {
  const TransactionFormDialog({super.key, this.existing});

  final FinanceTransaction? existing;

  @override
  State<TransactionFormDialog> createState() => _TransactionFormDialogState();
}

class _TransactionFormDialogState extends State<TransactionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late TransactionCategory _category;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing == null ? '' : '${existing.amount}',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _category = existing?.category ?? TransactionCategory.expense;
    _date = existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final amount = int.parse(_amountController.text.replaceAll(',', '').trim());
    Navigator.of(context).pop(
      TransactionFormResult(
        title: _titleController.text.trim(),
        amount: amount,
        category: _category,
        date: _date,
        notes: _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEdit = widget.existing != null;
    final formattedDate = DateFormat.yMMMd().format(_date);

    return AlertDialog(
      title: Text(
        isEdit ? l10n.trackerEditTransaction : l10n.trackerAddTransaction,
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('tx_title_input'),
                controller: _titleController,
                decoration: InputDecoration(labelText: l10n.trackerTitleLabel),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? l10n.trackerRequiredError
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('tx_amount_input'),
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l10n.trackerAmountLabel),
                validator: (val) {
                  final parsed = int.tryParse((val ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return l10n.trackerAmountError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<TransactionCategory>(
                key: const Key('tx_category_dropdown'),
                initialValue: _category,
                decoration: InputDecoration(labelText: l10n.trackerCategoryLabel),
                items: [
                  DropdownMenuItem(
                    value: TransactionCategory.earnedIncome,
                    child: Text(l10n.trackerEarnedIncome),
                  ),
                  DropdownMenuItem(
                    value: TransactionCategory.passiveIncome,
                    child: Text(l10n.trackerPassiveIncome),
                  ),
                  DropdownMenuItem(
                    value: TransactionCategory.expense,
                    child: Text(l10n.trackerExpenses),
                  ),
                  DropdownMenuItem(
                    value: TransactionCategory.assetPurchase,
                    child: Text(l10n.trackerAssetPurchase),
                  ),
                ],
                onChanged: (cat) {
                  if (cat != null) setState(() => _category = cat);
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.trackerDateLabel),
                subtitle: Text(formattedDate),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              TextFormField(
                key: const Key('tx_notes_input'),
                controller: _notesController,
                decoration: InputDecoration(labelText: l10n.trackerNotesLabel),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('tx_save_button'),
          onPressed: _submit,
          child: Text(l10n.trackerSave),
        ),
      ],
    );
  }
}
