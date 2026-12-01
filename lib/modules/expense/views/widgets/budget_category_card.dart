import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../app/theme/app_theme.dart';
import '../../../../core/constants/category_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/budget_category_model.dart';
import '../../controllers/expense_controller.dart';

class BudgetCategoryCard extends StatelessWidget {
  final BudgetCategoryModel category;
  final int spent;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  const BudgetCategoryCard({
    Key? key,
    required this.category,
    required this.spent,
    required this.onTap,
    required this.onQuickAdd,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final controller = Get.find<ExpenseController>();

    final limit = category.limit;
    final isOver = spent > limit;
    final ratio = limit > 0 ? spent / limit : (spent > 0 ? 2.0 : 0.0);
    final percent = (ratio * 100).round();
    final overPercent = ((ratio - 1) * 100).round();

    // Warna pos sendiri; berubah merah hanya saat over budget.
    final Color base = Color(category.colorValue);
    final Color accent = isOver ? context.expenseColor : base;
    final Color background = isOver ? context.expenseContainer : base.withOpacity(0.08);
    final Color borderColor = isOver ? context.expenseColor : base.withOpacity(0.35);

    return Obx(() {
      final hide = controller.hideAmounts;

      return Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: isOver ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: accent.withOpacity(0.15),
                      child: Icon(
                        CategoryPalette.iconFor(category.iconKey),
                        color: accent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.name,
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          if (category.subtitle.isNotEmpty)
                            Text(category.subtitle, style: textTheme.bodySmall?.copyWith(color: context.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _Badge(
                      label: isOver ? 'OVER $overPercent%' : '$percent%',
                      color: accent,
                      filled: isOver,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0.0, 1.0).toDouble(),
                    minHeight: 8,
                    color: accent,
                    backgroundColor: accent.withOpacity(0.15),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            CurrencyFormatter.format(spent, hide: hide),
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isOver ? context.expenseColor : textTheme.bodyMedium?.color,
                            ),
                          ),
                          Text(
                            'dari ${CurrencyFormatter.format(limit, hide: hide)}',
                            style: textTheme.bodySmall?.copyWith(color: context.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: onQuickAdd,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Catat'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent.withOpacity(0.15),
                        foregroundColor: accent,
                        elevation: 0,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final bool filled;

  const _Badge({
    Key? key,
    required this.label,
    required this.color,
    required this.filled,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: filled ? Colors.white : color,
        ),
      ),
    );
  }
}