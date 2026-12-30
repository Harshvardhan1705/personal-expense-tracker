import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';

/// Tab 1: Form screen for adding a new expense to Cloud Firestore.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, this.onExpenseSaved});

  /// Called when the user taps "View" on the post-save confirmation snackbar.
  final VoidCallback? onExpenseSaved;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _dateController = TextEditingController();
  final _notesController = TextEditingController();

  ExpenseCategory _selectedCategory = ExpenseCategory.food;
  DateTime _selectedDate = _todayDate();

  static DateTime _todayDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _dateController.text = AppFormatters.date(_selectedDate);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final isSaving = context.read<ExpenseProvider>().isSaving;
    if (isSaving) return;

    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
      helpText: 'Select expense date',
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
        _dateController.text = AppFormatters.date(_selectedDate);
      });
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _amountController.clear();
    _notesController.clear();
    setState(() {
      _selectedCategory = ExpenseCategory.food;
      _selectedDate = _todayDate();
      _dateController.text = AppFormatters.date(_selectedDate);
    });
  }

  Future<void> _saveExpense() async {
    FocusScope.of(context).unfocus();
    final expenseProvider = context.read<ExpenseProvider>();
    if (expenseProvider.isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final savedTitle = _titleController.text.trim();
    final parsedAmount = AppValidators.parseAmount(_amountController.text);

    final success = await expenseProvider.addExpense(
      title: savedTitle,
      amount: parsedAmount,
      category: _selectedCategory,
      date: _selectedDate,
      notes: _notesController.text,
    );

    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    if (success) {
      _resetForm();
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.primaryDark,
          content: Text(
            'Saved "$savedTitle" (${AppFormatters.currency(parsedAmount)})',
          ),
          action: widget.onExpenseSaved != null
              ? SnackBarAction(
                  label: 'View',
                  textColor: AppTheme.primarySoft,
                  onPressed: widget.onExpenseSaved!,
                )
              : null,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.danger,
          content: Text(
            expenseProvider.actionErrorMessage ??
                'Could not save expense. Please try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expenseProvider = context.watch<ExpenseProvider>();
    final isSaving = expenseProvider.isSaving;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _QuickTotalBanner(
                totalSpent: expenseProvider.totalSpent,
                expenseCount: expenseProvider.expenseCount,
                isLoading: expenseProvider.isLoading,
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('New Expense', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          'Fill in the details below to save to your account.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        CustomTextField(
                          controller: _titleController,
                          label: 'Expense Title',
                          hintText: 'e.g. Lunch, Metro Pass, Electricity Bill',
                          prefixIcon: Icons.edit_note_rounded,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          maxLength: AppValidators.maxTitleLength,
                          enabled: !isSaving,
                          validator: AppValidators.expenseTitle,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _amountController,
                          label: 'Amount (INR)',
                          hintText: '0.00',
                          prefixText: '₹ ',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          enabled: !isSaving,
                          validator: AppValidators.amount,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Category',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontSize: 13,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ExpenseCategory.values.map((category) {
                            final selected = _selectedCategory == category;
                            return ChoiceChip(
                              selected: selected,
                              onSelected: isSaving
                                  ? null
                                  : (_) => setState(
                                      () => _selectedCategory = category,
                                    ),
                              showCheckmark: false,
                              avatar: Icon(
                                category.icon,
                                size: 17,
                                color: selected
                                    ? category.color
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              label: Text(category.label),
                              selectedColor: category.backgroundColor,
                              side: BorderSide(
                                color: selected
                                    ? category.color.withValues(alpha: 0.65)
                                    : AppTheme.borderLight,
                                width: selected ? 1.4 : 1,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selected
                                    ? category.color
                                    : theme.colorScheme.onSurface,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        CustomTextField(
                          controller: _dateController,
                          label: 'Date',
                          prefixIcon: Icons.calendar_today_rounded,
                          readOnly: true,
                          enabled: !isSaving,
                          onTap: _pickDate,
                          suffixIcon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                          ),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _notesController,
                          label: 'Notes / Details (Optional)',
                          hintText: 'Add a short note or receipt reference',
                          prefixIcon: Icons.notes_rounded,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          maxLines: 3,
                          maxLength: AppValidators.maxNotesLength,
                          enabled: !isSaving,
                          validator: AppValidators.notes,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: isSaving ? null : _saveExpense,
                          icon: isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.3,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check_rounded, size: 20),
                          label: Text(isSaving ? 'Saving...' : 'Save Expense'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTotalBanner extends StatelessWidget {
  const _QuickTotalBanner({
    required this.totalSpent,
    required this.expenseCount,
    required this.isLoading,
  });

  final double totalSpent;
  final int expenseCount;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.primarySoft.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Spent So Far',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    color: AppTheme.primaryDark.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  isLoading ? 'Syncing...' : AppFormatters.currency(totalSpent),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.primaryDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 16.5,
                  ),
                ),
              ],
            ),
          ),
          if (!isLoading)
            Text(
              expenseCount == 1 ? '1 entry' : '$expenseCount entries',
              style: const TextStyle(
                color: AppTheme.primaryDark,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
