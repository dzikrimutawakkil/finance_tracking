import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/page_header.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/transaction_model.dart';
import '../controllers/transaction_history_controller.dart';
import 'widgets/transaction_tile.dart';
import 'widgets/filter_bottom_sheet.dart';

class TransactionHistoryView extends GetView<TransactionHistoryController> {
  const TransactionHistoryView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Check if pushed from category card or pocket card (has arguments)
    final args = Get.arguments;
    final isFromCategory = args is Map<String, dynamic> && args['categoryId'] != null;
    final isFromPocket = args is Map<String, dynamic> && args['pocketId'] != null;
    final isFromDeepLink = isFromCategory || isFromPocket;

    // Apply filter immediately if arguments exist
    if (isFromCategory) {
      final categoryId = args['categoryId'] as String?;
      final month = args['month'] as DateTime?;
      if (categoryId != null && month != null) {
        // Use addPostFrameCallback to ensure controller is ready
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.filterByCategory(categoryId, month);
        });
      }
    } else if (isFromPocket) {
      final pocketId = args['pocketId'] as String?;
      if (pocketId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.filterByPocket(pocketId);
        });
      }
    }

    // Clear filters when popping back from filtered view
    return WillPopScope(
      onWillPop: () async {
        if (isFromDeepLink) {
          controller.clearFilters();
        }
        return true;
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverPageHeader(
              currentTab: 3,
              onFilterTap: () => _showFilterBottomSheet(context),
              showBackButton: isFromDeepLink,
            ),
            // Search bar
            SliverToBoxAdapter(
              child: Padding(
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
                  ),
                ),
              ),
            ),
            // Type filter chips
            SliverToBoxAdapter(
              child: Obx(() => SingleChildScrollView(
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
                          color: context.expenseColor,
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Spare',
                          selected: controller.selectedType.value == TransactionType.saving,
                          onTap: () => controller.setType(TransactionType.saving),
                          color: context.savingColor,
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Pemasukan',
                          selected: controller.selectedType.value == TransactionType.income,
                          onTap: () => controller.setType(TransactionType.income),
                          color: context.incomeColor,
                        ),
                      ],
                    ),
                  )),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            // Date range indicator
            SliverToBoxAdapter(
              child: Obx(() {
                if (controller.startDate.value != null || controller.endDate.value != null) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: context.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.date_range, size: 16, color: context.onPrimaryContainer),
                          const SizedBox(width: 8),
                          Text(
                            _buildDateRangeLabel(),
                            style: textTheme.bodySmall?.copyWith(color: context.onPrimaryContainer),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              controller.startDate.value = null;
                              controller.endDate.value = null;
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: context.onPrimaryContainer,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 0),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Hapus'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            // Transaction list
            SliverFillRemaining(
              hasScrollBody: false,
              child: Obx(() {
                final transactions = controller.filteredTransactions;

                if (transactions.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 80,
                            color: context.onSurfaceVariant.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada transaksi',
                            style: textTheme.titleMedium?.copyWith(color: context.onSurfaceVariant),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            controller.searchQuery.value.isNotEmpty
                                ? 'Coba ubah kata kunci pencarian'
                                : 'Transaksi akan muncul di sini setelah Anda mencatatnya',
                            style: textTheme.bodyMedium?.copyWith(color: context.onSurfaceVariant.withOpacity(0.7)),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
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
    final scheme = Theme.of(context).colorScheme;
    final effectiveColor = color ?? scheme.primary;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: effectiveColor.withOpacity(0.15),
      checkmarkColor: effectiveColor,
      labelStyle: TextStyle(
        color: selected ? effectiveColor : context.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(
        color: selected ? effectiveColor : context.outlineVariant,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: context.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
    );
  }
}