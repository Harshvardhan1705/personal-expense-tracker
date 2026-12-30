import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/expense_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/summary_card.dart';

/// Tab 2: Displays the authenticated user's expenses in real time from
/// Cloud Firestore, sorted most recent first, with a Total Spent header.
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key, this.onAddExpenseTap});

  /// Switches to the Add Expense tab when the user taps the empty-state CTA.
  final VoidCallback? onAddExpenseTap;

  Future<void> _confirmDelete(
    BuildContext context,
    ExpenseModel expense,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text(
          'Remove "${expense.title}" permanently from your expense history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.danger,
              minimumSize: const Size(0, 42),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final provider = context.read<ExpenseProvider>();
    final success = await provider.deleteExpense(expense.id);
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: success ? AppTheme.primaryDark : AppTheme.danger,
        content: Text(
          success
              ? 'Deleted "${expense.title}".'
              : (provider.actionErrorMessage ?? 'Failed to delete expense.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expenseProvider = context.watch<ExpenseProvider>();
    final expenses = expenseProvider.expenses;

    if (expenseProvider.isLoading) {
      return const LoadingWidget(message: 'Loading your expenses...');
    }

    if (expenseProvider.errorMessage != null) {
      return _ErrorState(
        message: expenseProvider.errorMessage!,
        onRetry: expenseProvider.retry,
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: SummaryCard(
                      totalSpent: expenseProvider.totalSpent,
                      expenseCount: expenseProvider.expenseCount,
                      latestCategoryLabel: expenses.isNotEmpty
                          ? expenses.first.category.label
                          : null,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 22)),
                  if (expenses.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(onAddExpenseTap: onAddExpenseTap),
                    )
                  else ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Text(
                              'Recent Expenses',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: 18,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Newest first',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverList.separated(
                      itemCount: expenses.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final expense = expenses[index];
                        return ExpenseCard(
                          expense: expense,
                          onDelete: () => _confirmDelete(context, expense),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({this.onAddExpenseTap});

  final VoidCallback? onAddExpenseTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppTheme.primarySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 34,
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(height: 18),
            Text('No expenses yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Your saved expenses will appear here automatically in real time.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (onAddExpenseTap != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(200, 48)),
                onPressed: onAddExpenseTap,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add First Expense'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppTheme.dangerSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.cloud_off_rounded,
                      color: AppTheme.danger,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Unable to load expenses',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
