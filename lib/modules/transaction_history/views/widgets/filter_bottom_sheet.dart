import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/transaction_history_controller.dart';

class FilterBottomSheet extends GetView<TransactionHistoryController> {
  const FilterBottomSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      'Filter Transaksi',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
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
              const Divider(height: 1),
              // Content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Date Range
                    Text(
                      'Rentang Tanggal',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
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
                        ),
                        _TypeFilterChip(
                          label: 'Pengeluaran',
                          selected: controller.selectedType.value == 'expense',
                          color: Colors.red,
                          onTap: () => controller.setType('expense'),
                        ),
                        _TypeFilterChip(
                          label: 'Spare',
                          selected: controller.selectedType.value == 'saving',
                          color: Colors.blue,
                          onTap: () => controller.setType('saving'),
                        ),
                        _TypeFilterChip(
                          label: 'Pemasukan',
                          selected: controller.selectedType.value == 'income',
                          color: Colors.green,
                          onTap: () => controller.setType('income'),
                        ),
                      ],
                    )),
                  ],
                ),
              ),
              // Apply button
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          suffixIcon: date != null
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: onClear,
                  tooltip: 'Hapus',
                )
              : null,
        ),
        child: Text(
          date != null
              ? '${date!.day}/${date!.month}/${date!.year}'
              : 'Pilih tanggal',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: date != null ? null : Colors.grey.shade500,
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
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: Theme.of(context).colorScheme.onPrimaryContainer,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _TypeFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;

  const _TypeFilterChip({
    Key? key,
    required this.label,
    required this.selected,
    this.color,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: effectiveColor.withOpacity(0.15),
      checkmarkColor: effectiveColor,
      labelStyle: TextStyle(
        color: selected ? effectiveColor : null,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(
        color: selected ? effectiveColor : Colors.grey.shade300,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}