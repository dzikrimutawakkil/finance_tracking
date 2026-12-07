import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../app/theme/app_theme.dart';
import '../../../../core/constants/category_palette.dart';
import '../../controllers/transaction_history_controller.dart';

class FilterBottomSheet extends GetView<TransactionHistoryController> {
  const FilterBottomSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.onSurfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Text(
                      'Filter Transaksi',
                      style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        controller.clearFilters();
                        Get.back();
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: context.outlineVariant),
              // Content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Date Range
                    Text(
                      'Rentang Tanggal',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Obx(() => _DateField(
                            label: 'Dari Tanggal',
                            date: controller.startDate.value,
                            onTap: () => controller.pickStartDate(context),
                            onClear: () => controller.startDate.value = null,
                          )),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Obx(() => _DateField(
                            label: 'Sampai Tanggal',
                            date: controller.endDate.value,
                            onTap: () => controller.pickEndDate(context),
                            onClear: () => controller.endDate.value = null,
                          )),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Quick date presets
                    Text(
                      'Preset Cepat',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _PresetChip(
                          label: 'Hari Ini',
                          onTap: () {
                            final now = DateTime.now();
                            controller.startDate.value = DateTime(now.year, now.month, now.day);
                            controller.endDate.value = DateTime(now.year, now.month, now.day, 23, 59, 59);
                          },
                        ),
                        _PresetChip(
                          label: 'Minggu Ini',
                          onTap: () {
                            final now = DateTime.now();
                            // Senin = 1, Minggu = 7. Hitung hari ke Senin lalu (0=Senin, 6=Minggu)
                            final daysToMonday = (now.weekday - 1) % 7;
                            final startOfWeek = now.subtract(Duration(days: daysToMonday));
                            final endOfWeek = startOfWeek.add(const Duration(days: 6));
                            controller.startDate.value = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
                            controller.endDate.value = DateTime(endOfWeek.year, endOfWeek.month, endOfWeek.day, 23, 59, 59);
                          },
                        ),
                        _PresetChip(
                          label: 'Bulan Ini',
                          onTap: () {
                            final now = DateTime.now();
                            controller.startDate.value = DateTime(now.year, now.month, 1);
                            controller.endDate.value = DateTime(now.year, now.month, now.day, 23, 59, 59);
                          },
                        ),
                        _PresetChip(
                          label: 'Bulan Lalu',
                          onTap: () {
                            final now = DateTime.now();
                            final lastMonth = DateTime(now.year, now.month - 1, 1);
                            final endOfLastMonth = DateTime(now.year, now.month, 0, 23, 59, 59);
                            controller.startDate.value = lastMonth;
                            controller.endDate.value = endOfLastMonth;
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Type filter
                    Text(
                      'Tipe Transaksi',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    Obx(() => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _TypeFilterChip(
                          label: 'Semua',
                          selected: controller.selectedType.value == 'all',
                          onTap: () => controller.setType('all'),
                          color: Theme.of(context).primaryColor,
                        ),
                        _TypeFilterChip(
                          label: 'Pengeluaran',
                          selected: controller.selectedType.value == 'expense',
                          color: context.expenseColor,
                          onTap: () => controller.setType('expense'),
                        ),
                        _TypeFilterChip(
                          label: 'Spare',
                          selected: controller.selectedType.value == 'saving',
                          color: context.savingColor,
                          onTap: () => controller.setType('saving'),
                        ),
                        _TypeFilterChip(
                          label: 'Pemasukan',
                          selected: controller.selectedType.value == 'income',
                          color: context.incomeColor,
                          onTap: () => controller.setType('income'),
                        ),
                      ],
                    )),
                    // Category filter (only for expense type)
                    Obx(() {
                      final isExpenseFilter = controller.selectedType.value == 'expense' || controller.selectedType.value == 'all';
                      if (!isExpenseFilter) return const SizedBox.shrink();

                      final categories = controller.categories;
                      if (categories.isEmpty) return const SizedBox.shrink();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          Text(
                            'Kategori Pengeluaran',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 12),
                          Obx(() => Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _CategoryFilterChip(
                                label: 'Semua Kategori',
                                selected: controller.currentCategoryId.value == null,
                                onTap: () => controller.setCategoryFilter(null),
                                color: Theme.of(context).primaryColor,
                              ),
                              ...categories.map((cat) => _CategoryFilterChip(
                                label: cat.name,
                                icon: CategoryPalette.iconFor(cat.iconKey),
                                color: Color(cat.colorValue),
                                selected: controller.currentCategoryId.value == cat.id,
                                onTap: () => controller.setCategoryFilter(cat.id),
                              )),
                            ],
                          )),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              // Apply button
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Terapkan Filter', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _DateField({
    Key? key,
    required this.label,
    required this.date,
    required this.onTap,
    required this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          suffixIcon: date != null
              ? IconButton(
                  icon: Icon(Icons.clear, size: 20, color: context.onSurfaceVariant),
                  onPressed: onClear,
                  tooltip: 'Hapus',
                )
              : null,
        ),
        child: Text(
          date != null
              ? '${date!.day}/${date!.month}/${date!.year}'
              : 'Pilih tanggal',
          style: textTheme.bodyMedium?.copyWith(
            color: date != null ? Theme.of(context).textTheme.bodyMedium?.color : context.onSurfaceVariant.withOpacity(0.6),
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PresetChip({
    Key? key,
    required this.label,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: context.primaryContainer,
      labelStyle: TextStyle(
        color: context.onPrimaryContainer,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide(color: context.outlineVariant),
    );
  }
}

class _TypeFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeFilterChip({
    Key? key,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: color.withOpacity(0.15),
      checkmarkColor: color,
      labelStyle: TextStyle(
        color: selected ? color : context.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(
        color: selected ? color : context.outlineVariant,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: context.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryFilterChip({
    Key? key,
    required this.label,
    this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      avatar: icon != null
          ? CircleAvatar(
              radius: 12,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 14),
            )
          : null,
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: color.withOpacity(0.15),
      checkmarkColor: color,
      labelStyle: TextStyle(
        color: selected ? color : context.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(
        color: selected ? color : context.outlineVariant,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: context.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    );
  }
}