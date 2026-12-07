import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/budget_category_model.dart';
import '../../../data/models/saving_pocket_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/finance_repository.dart';

class TransactionHistoryController extends GetxController {
  final FinanceRepository _repo = Get.find<FinanceRepository>();

  final RxList<TransactionModel> filteredTransactions = <TransactionModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedType = 'all'.obs; // all, expense, saving, income
  final Rx<DateTime?> startDate = Rx<DateTime?>(null);
  final Rx<DateTime?> endDate = Rx<DateTime?>(null);
  final Rx<String?> currentCategoryId = Rx<String?>(null);

  List<BudgetCategoryModel> get categories => _repo.categories.toList();
  List<SavingPocketModel> get pockets => _repo.pockets.toList();

  // Settings
  bool get hideAmounts => _repo.hideAmounts.value;
  void toggleHideAmounts() => _repo.setHideAmounts(!_repo.hideAmounts.value);

  @override
  void onInit() {
    super.onInit();
    _applyFilters();
    ever(_repo.transactions, (_) => _applyFilters());
    ever(searchQuery, (_) => _applyFilters());
    ever(selectedType, (_) => _applyFilters());
    ever(startDate, (_) => _applyFilters());
    ever(endDate, (_) => _applyFilters());
  }

  @override
  void onReady() {
    super.onReady();
    // Check if we came from expense view with arguments (not just tab switch)
    final args = Get.arguments;
    if (args is Map<String, dynamic> && args['categoryId'] != null) {
      final categoryId = args['categoryId'] as String?;
      final month = args['month'] as DateTime?;
      if (categoryId != null && month != null) {
        filterByCategory(categoryId, month);
      }
    }
  }

  void _applyFilters() {
    List<TransactionModel> result = _repo.transactions.toList();

    // Filter by search query (note)
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      result = result.where((t) => t.note.toLowerCase().contains(query)).toList();
    }

    // Filter by type
    if (selectedType.value != 'all') {
      result = result.where((t) => t.type == selectedType.value).toList();
    }

    // Filter by category ID (for expense type) - use stored category ID
    if (currentCategoryId.value != null && selectedType.value == TransactionType.expense) {
      result = result.where((t) => t.targetId == currentCategoryId.value).toList();
    }

    // Filter by pocket ID (for saving type) - use stored pocket ID (same field)
    if (currentCategoryId.value != null && selectedType.value == TransactionType.saving) {
      result = result.where((t) => t.targetId == currentCategoryId.value).toList();
    }

    // Filter by date range
    if (startDate.value != null) {
      result = result.where((t) => t.date.isAfter(startDate.value!.subtract(const Duration(days: 1)))).toList();
    }
    if (endDate.value != null) {
      final endOfDay = DateTime(endDate.value!.year, endDate.value!.month, endDate.value!.day, 23, 59, 59);
      result = result.where((t) => t.date.isBefore(endOfDay.add(const Duration(days: 1)))).toList();
    }

    // Sort by date descending (newest first)
    result.sort((a, b) => b.date.compareTo(a.date));

    filteredTransactions.assignAll(result);
  }

  void setSearchQuery(String query) => searchQuery.value = query;

  void setType(String type) => selectedType.value = type;

  Future<void> pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate.value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) startDate.value = picked;
  }

  Future<void> pickEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate.value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) endDate.value = picked;
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedType.value = 'all';
    startDate.value = null;
    endDate.value = null;
    currentCategoryId.value = null;
  }

  /// Set filter for specific category and month (called from expense view)
  void filterByCategory(String categoryId, DateTime month) {
    selectedType.value = TransactionType.expense;
    startDate.value = DateTime(month.year, month.month, 1);
    endDate.value = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    // Store categoryId for filtering
    currentCategoryId.value = categoryId;
    _applyFilters();
  }

  /// Set filter for specific pocket (called from savings view)
  void filterByPocket(String pocketId) {
    selectedType.value = TransactionType.saving;
    startDate.value = null;
    endDate.value = null;
    currentCategoryId.value = pocketId; // Reuse the same field for pocket filtering
    _applyFilters();
  }

  /// Set category filter from filter bottom sheet
  void setCategoryFilter(String? categoryId) {
    currentCategoryId.value = categoryId;
    // If selecting a category, ensure type is expense
    if (categoryId != null) {
      selectedType.value = TransactionType.expense;
    }
    _applyFilters();
  }

  Future<void> editTransaction(TransactionModel transaction) async {
    final updated = await Get.toNamed(
      '/transaction-edit',
      arguments: transaction,
    ) as TransactionModel?;

    if (updated != null) {
      await _repo.updateTransaction(updated);
      Get.snackbar(
        'Berhasil',
        'Transaksi diperbarui',
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  Future<void> deleteTransaction(String id) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: const Text('Transaksi ini akan dihapus permanen. Lanjutkan?'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _repo.deleteTransaction(id);
      Get.snackbar(
        'Berhasil',
        'Transaksi dihapus',
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  String getTypeLabel(String type) {
    switch (type) {
      case TransactionType.expense:
        return 'Pengeluaran';
      case TransactionType.saving:
        return 'Spare';
      case TransactionType.income:
        return 'Pemasukan';
      default:
        return type;
    }
  }

  Color getTypeColor(String type) {
    switch (type) {
      case TransactionType.expense:
        return Colors.red;
      case TransactionType.saving:
        return Colors.blue;
      case TransactionType.income:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData getTypeIcon(String type) {
    switch (type) {
      case TransactionType.expense:
        return Icons.arrow_upward;
      case TransactionType.saving:
        return Icons.savings;
      case TransactionType.income:
        return Icons.arrow_downward;
      default:
        return Icons.help;
    }
  }
}