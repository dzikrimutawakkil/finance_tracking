import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/transaction_model.dart';
import '../controllers/transaction_history_controller.dart';
import 'widgets/transaction_tile.dart';
import 'widgets/filter_bottom_sheet.dart';

class TransactionHistoryView extends GetView<TransactionHistoryController> {
  const TransactionHistoryView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          IconButton(
            tooltip: 'Filter',
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
          Obx(() {
            if (controller.searchQuery.value.isNotEmpty ||
                controller.selectedType.value != 'all' ||
                controller.startDate.value != null ||
                controller.endDate.value != null) {
              return IconButton(
                tooltip: 'Hapus Filter',
                icon: const Icon(Icons.clear_all),
                onPressed: controller.clearFilters,
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: controller.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Cari catatan...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Obx(() {
                  if (controller.searchQuery.value.isNotEmpty) {
                    return IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        controller.setSearchQuery('');
                      },
                    );
                  }
                  return const SizedBox.shrink();
                }),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
            ),
          ),
          // Type filter chips
          Obx(() => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Semua',
                  selected: controller.selectedType.value == 'all',
                  onTap: () => controller.setType('all'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Pengeluaran',
                  selected: controller.selectedType.value == TransactionType.expense,
                  onTap: () => controller.setType(TransactionType.expense),
                  color: Colors.red,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Spare',
                  selected: controller.selectedType.value == TransactionType.saving,
                  onTap: () => controller.setType(TransactionType.saving),
                  color: Colors.blue,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Pemasukan',
                  selected: controller.selectedType.value == TransactionType.income,
                  onTap: () => controller.setType(TransactionType.income),
                  color: Colors.green,
                ),
              ],
            ),
          )),
          const SizedBox(height: 8),
          // Date range indicator
          Obx(() {
            if (controller.startDate.value != null || controller.endDate.value != null) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Icon(Icons.date_range, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(
                      _buildDateRangeLabel(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        controller.startDate.value = null;
                        controller.endDate.value = null;
                      },
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          const SizedBox(height: 8),
          // Transaction list
          Expanded(
            child: Obx(() {
              final transactions = controller.filteredTransactions;

              if (transactions.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada transaksi',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.searchQuery.value.isNotEmpty
                            ? 'Coba ubah kata kunci pencarian'
                            : 'Transaksi akan muncul di sini setelah Anda mencatatnya',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade500),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: transactions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final tx = transactions[index];
                  return TransactionTile(
                    transaction: tx,
                    typeLabel: controller.getTypeLabel(tx.type),
                    typeColor: controller.getTypeColor(tx.type),
                    typeIcon: controller.getTypeIcon(tx.type),
                    onTap: () => controller.editTransaction(tx),
                    onDelete: () => controller.deleteTransaction(tx.id),
                    getTargetName: _getTargetName,
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/transaction-input'),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Transaksi'),
      ),
    );
  }

  String _buildDateRangeLabel() {
    final start = controller.startDate.value;
    final end = controller.endDate.value;
    if (start != null && end != null) {
      return '${CurrencyFormatter.dateLabel(start)} - ${CurrencyFormatter.dateLabel(end)}';
    } else if (start != null) {
      return 'Dari ${CurrencyFormatter.dateLabel(start)}';
    } else if (end != null) {
      return 'Sampai ${CurrencyFormatter.dateLabel(end)}';
    }
    return '';
  }

  String _getTargetName(TransactionModel tx) {
    if (tx.type == TransactionType.expense) {
      final cat = controller.categories.firstWhereOrNull((c) => c.id == tx.targetId);
      return cat?.name ?? tx.targetId;
    } else if (tx.type == TransactionType.saving) {
      final pocket = controller.pockets.firstWhereOrNull((p) => p.id == tx.targetId);
      return pocket?.name ?? tx.targetId;
    } else {
      return IncomeSource.labels[tx.targetId] ?? tx.targetId;
    }
  }

  void _showFilterBottomSheet(BuildContext context) {
    Get.bottomSheet(
      const FilterBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  const _FilterChip({
    Key? key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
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