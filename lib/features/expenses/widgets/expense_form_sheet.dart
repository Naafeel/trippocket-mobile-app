import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:trippocket/models/travel_expense.dart';
import 'package:trippocket/providers/expense_provider.dart';

/// Modal bottom sheet for adding or editing a travel expense.
class ExpenseFormSheet extends StatefulWidget {
  const ExpenseFormSheet({super.key, this.existingExpense});

  final TravelExpense? existingExpense;

  @override
  State<ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<ExpenseFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late String _selectedCategory;
  late String _selectedPaymentMethod;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final expense = widget.existingExpense;
    _titleController = TextEditingController(text: expense?.title ?? '');
    _amountController = TextEditingController(
      text: expense != null
          ? (expense.amountMinor / 100).toStringAsFixed(2)
          : '',
    );
    _notesController = TextEditingController(text: expense?.notes ?? '');
    _selectedCategory = expense?.category ?? TravelExpense.categories.first;
    _selectedPaymentMethod =
        expense?.paymentMethod ?? TravelExpense.paymentMethods.first;
    _selectedDate = expense?.expenseDate ?? DateTime.now();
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
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String? _validateAmount(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Amount in LKR is required.';
    }
    final minor = TravelExpense.parseLkrToMinor(trimmed);
    if (minor == null || minor <= 0) {
      return 'Enter a valid positive amount (max 2 decimals).';
    }
    if (minor > TravelExpense.maxAmountMinor) {
      return 'Amount exceeds maximum supported limit.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final amountMinor = TravelExpense.parseLkrToMinor(_amountController.text);
    if (amountMinor == null) return;

    final provider = context.read<ExpenseProvider>();
    final bool success;
    if (widget.existingExpense == null) {
      success = await provider.addExpense(
        title: _titleController.text,
        amountMinor: amountMinor,
        category: _selectedCategory,
        expenseDate: _selectedDate,
        paymentMethod: _selectedPaymentMethod,
        notes: _notesController.text,
      );
    } else {
      success = await provider.updateExpense(
        widget.existingExpense!.copyWith(
          title: _titleController.text,
          amountMinor: amountMinor,
          category: _selectedCategory,
          expenseDate: _selectedDate,
          paymentMethod: _selectedPaymentMethod,
          notes: _notesController.text,
        ),
      );
    }

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<ExpenseProvider>().isSubmitting;
    final localizations = MaterialLocalizations.of(context);
    final isEditing = widget.existingExpense != null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEditing ? 'Edit Expense' : 'Add Expense',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Expense Title'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Expense title is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountController,
                  enabled: !isSubmitting,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Amount (LKR)'),
                  validator: _validateAmount,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: TravelExpense.categories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() {
                              _selectedCategory = value;
                            });
                          }
                        },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedPaymentMethod,
                  decoration: const InputDecoration(
                    labelText: 'Payment Method',
                  ),
                  items: TravelExpense.paymentMethods
                      .map(
                        (method) => DropdownMenuItem(
                          value: method,
                          child: Text(method),
                        ),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() {
                              _selectedPaymentMethod = value;
                            });
                          }
                        },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: isSubmitting ? null : _pickDate,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(
                    'Date: ${localizations.formatCompactDate(_selectedDate)}',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  enabled: !isSubmitting,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: isSubmitting ? null : _submit,
                  child: isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditing ? 'Save Changes' : 'Save Expense'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
