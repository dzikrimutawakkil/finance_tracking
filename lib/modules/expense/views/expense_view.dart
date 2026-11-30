import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/currency_formatter.dart';
import '../controllers/expense_controller.dart';
import 'widgets/budget_category_card.dart';

class ExpenseView extends GetView<ExpenseController> {
  const ExpenseView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengeluaran Bulanan'),
        actions: [
          IconButton(
            tooltip: 'Kelola pos',
            icon: const Icon(Icons.tune),
            onPressed: controller.openManage,
          ),
        ],
      ),
      body: Obx(() {
        final categories = controller.categories;
        final monthLabel = controller.monthLabel;
        final totalSpent = controller.totalSpent;
        final totalLimit = controller.totalLimit;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _MonthSelector(
              label: monthLabel,
              onPrevious: controller.previousMonth,
              onNext: controller.nextMonth,
            ),
            const SizedBox(height: 8),
            _TotalSummaryCard(spent: totalSpent, limit: totalLimit),
            const SizedBox(height: 20),
            Text(
              'Pos Pengeluaran',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Tombol Catat untuk input cepat. Ketuk kartu untuk ubah kuota.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            for (final c in categories)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BudgetCategoryCard(
                  category: c,
                  spent: controller.spentFor(c.id),
                  onTap: () => controller.editLimit(c),
                  onQuickAdd: () => controller.quickAdd(c),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _MonthSelector({
    Key? key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Bulan sebelumnya',
        ),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        IconButton(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
          tooltip: 'Bulan berikutnya',
        ),
      ],
    );
  }
}

class _TotalSummaryCard extends StatelessWidget {
  final int spent;
  final int limit;

  const _TotalSummaryCard({Key? key, required this.spent, required this.limit})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isOver = spent > limit;
    final ratio = limit > 0 ? spent / limit : (spent > 0 ? 2.0 : 0.0);
    final percent = (ratio * 100).round();
    final overPercent = ((ratio - 1) * 100).round();
    final remaining = limit - spent;

    final Color accent = isOver ? Colors.red : scheme.primary;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: isOver ? Colors.red.shade50 : scheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isOver ? Colors.red : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Total Pengeluaran', style: textTheme.titleSmall),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOver ? Colors.red : accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isOver ? 'OVER $overPercent%' : '$percent%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isOver ? Colors.white : accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              CurrencyFormatter.format(spent),
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: isOver ? Colors.red.shade700 : null,
              ),
            ),
            Text(
              'dari pagu ${CurrencyFormatter.format(limit)}',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0).toDouble(),
                minHeight: 10,
                color: accent,
                backgroundColor: accent.withOpacity(0.18),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isOver
                  ? 'Melebihi pagu ${CurrencyFormatter.format(-remaining)}'
                  : 'Sisa pagu ${CurrencyFormatter.format(remaining)}',
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isOver ? Colors.red.shade700 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
