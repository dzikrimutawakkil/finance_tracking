import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../app/theme/app_theme.dart';
import '../../../../core/constants/category_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/saving_pocket_model.dart';
import '../../controllers/savings_controller.dart';

class SavingPocketCard extends StatelessWidget {
  final SavingPocketModel pocket;
  final VoidCallback onEditTarget;
  final VoidCallback onDelete;
  final VoidCallback onQuickSave;
  final VoidCallback? onTap;

  const SavingPocketCard({
    Key? key,
    required this.pocket,
    required this.onEditTarget,
    required this.onDelete,
    required this.onQuickSave,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final controller = Get.find<SavingsController>();

    final target = pocket.target;
    final balance = pocket.balance;
    final isComplete = pocket.target > 0 && pocket.balance >= pocket.target;
    final ratio = pocket.progress.clamp(0.0, 1.0);
    final percent = (ratio * 100).round();

    // Warna kantong sendiri; berubah hijau hanya saat target tercapai.
    final Color base = Color(pocket.colorValue);
    final Color accent = isComplete ? context.incomeColor : base;
    final Color background = isComplete ? context.incomeContainer : base.withOpacity(0.08);
    final Color borderColor = isComplete ? context.incomeColor : base.withOpacity(0.35);

    return Obx(() {
      final hide = controller.hideAmounts;

      return Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: isComplete ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap ?? onEditTarget,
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
                        CategoryPalette.iconFor(pocket.iconKey),
                        color: accent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        pocket.name,
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _Badge(
                      label: isComplete ? 'SELESAI' : '$percent%',
                      color: accent,
                      filled: isComplete,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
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
                            CurrencyFormatter.format(balance, hide: hide),
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isComplete ? context.incomeColor : textTheme.bodyMedium?.color,
                            ),
                          ),
                          Text(
                            'target ${CurrencyFormatter.format(target, hide: hide)}',
                            style: textTheme.bodySmall?.copyWith(color: context.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: onQuickSave,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Tabung'),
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