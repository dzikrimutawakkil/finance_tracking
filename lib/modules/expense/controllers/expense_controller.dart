import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/category_palette.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/amount_dialog.dart';
import '../../../data/models/budget_category_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/finance_repository.dart';
import '../../home/controllers/home_controller.dart';
import '../../transaction_history/controllers/transaction_history_controller.dart';
import '../views/manage_categories_view.dart';
import '../views/widgets/category_form_dialog.dart';
import '../views/widgets/quick_expense_dialog.dart';

class ExpenseController extends GetxController {
  final FinanceRepository _repo = Get.find<FinanceRepository>();

  /// Bulan aktif (selalu tanggal 1).
  final Rx<DateTime> selectedMonth =
      DateTime(DateTime.now().year, DateTime.now().month).obs;

  List<BudgetCategoryModel> get categories => _repo.categories.toList();

  String get monthKey => CurrencyFormatter.monthKey(selectedMonth.value);

  String get monthLabel => CurrencyFormatter.monthLabel(selectedMonth.value);

  int spentFor(String categoryId) =>
      _repo.spentForCategory(categoryId, monthKey);

  int get totalLimit =>
      _repo.categories.fold<int>(0, (sum, c) => sum + c.limit);

  int get totalSpent =>
      _repo.categories.fold<int>(0, (sum, c) => sum + spentFor(c.id));

  // Settings
  bool get hideAmounts => _repo.hideAmounts.value;
  void toggleHideAmounts() => _repo.setHideAmounts(!_repo.hideAmounts.value);

  void previousMonth() {
    final m = selectedMonth.value;
    selectedMonth.value = DateTime(m.year, m.month - 1);
  }

  void nextMonth() {
    final m = selectedMonth.value;
    selectedMonth.value = DateTime(m.year, m.month + 1);
  }

  // ------------------------------------------------------------ lihat riwayat transaksi per kategori
  Future<void> viewCategoryTransactions(BudgetCategoryModel category) async {
    final historyController = Get.find<TransactionHistoryController>();
    historyController.filterByCategory(category.id, selectedMonth.value);
    // Switch to history tab (index 3)
    final homeController = Get.find<HomeController>();
    homeController.changeTab(3);
  }

  // ------------------------------------------------------------ kuota (keep for manage categories)
  Future<void> editLimit(BudgetCategoryModel category) async {
    final value = await Get.dialog<int>(
      AmountDialog(
        title: 'Ubah kuota ${category.name}',
        label: 'Kuota bulanan',
        initialValue: category.limit,
      ),
    );
    if (value != null) {
      await _repo.updateCategoryLimit(category.id, value);
    }
  }

  // ------------------------------------------------------- input cepat
  Future<void> quickAdd(BudgetCategoryModel category) async {
    final month = selectedMonth.value;
    final result = await Get.dialog<QuickExpenseResult>(
      QuickExpenseDialog(
        categoryName: category.name,
        color: Color(category.colorValue),
        remaining: category.limit - spentFor(category.id),
      ),
    );
    if (result == null) return;

    // Bulan berjalan -> sekarang; bulan lain -> akhir bulan yang sedang dilihat.
    final now = DateTime.now();
    final date = (now.year == month.year && now.month == month.month)
        ? now
        : DateTime(month.year, month.month + 1, 0, 12);

    final tx = TransactionModel(
      id: now.microsecondsSinceEpoch.toString(),
      type: TransactionType.expense,
      amount: result.amount,
      targetId: category.id,
      note: result.note,
      date: date,
    );
    await _repo.addTransaction(tx);

    var message =
        '${CurrencyFormatter.format(result.amount)} dicatat di ${category.name}.';
    if (spentFor(category.id) > category.limit) {
      message += ' ⚠ Melebihi kuota.';
    }
    Get.snackbar(
      'Tercatat',
      message,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 5),
      mainButton: TextButton(
        onPressed: () {
          _repo.deleteTransaction(tx.id);
          Get.closeCurrentSnackbar();
        },
        child: const Text('Batalkan'),
      ),
    );
  }

  // ------------------------------------------------------ kelola pos
  void openManage() => Get.to<void>(() => const ManageCategoriesView());

  Future<void> addCategory() async {
    final result = await Get.dialog<CategoryFormResult>(
      CategoryFormDialog(
        title: 'Pos Baru',
        defaultColorValue:
            CategoryPalette.colorValueAt(_repo.categories.length),
      ),
    );
    if (result == null) return;
    await _repo.addCategory(
      name: result.name,
      limit: result.limit,
      iconKey: result.iconKey,
      colorValue: result.colorValue,
      subtitle: result.subtitle,
    );
  }

  Future<void> editCategory(BudgetCategoryModel category) async {
    final result = await Get.dialog<CategoryFormResult>(
      CategoryFormDialog(
        title: 'Ubah Pos',
        initial: category,
        defaultColorValue: category.colorValue,
      ),
    );
    if (result == null) return;
    await _repo.updateCategory(
      category.copyWith(
        name: result.name,
        subtitle: result.subtitle,
        limit: result.limit,
        iconKey: result.iconKey,
        colorValue: result.colorValue,
      ),
    );
  }

  Future<void> deleteCategory(BudgetCategoryModel category) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus pos?'),
        content: Text(
          '"${category.name}" akan dihapus dari daftar. Catatan pengeluaran '
          'lamanya tetap terhitung di sisa kas, tetapi tidak muncul di pos '
          'mana pun.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _repo.deleteCategory(category.id);
    }
  }

  Future<void> reorderCategories(int oldIndex, int newIndex) =>
      _repo.reorderCategories(oldIndex, newIndex);
}
