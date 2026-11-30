import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/budget_category_model.dart';
import '../../../data/models/saving_pocket_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/finance_repository.dart';

class TransactionInputController extends GetxController {
  final FinanceRepository _repo = Get.find<FinanceRepository>();

  final RxString selectedType = TransactionType.expense.obs;
  final RxnString selectedCategoryId = RxnString();
  final RxnString selectedPocketId = RxnString();
  final RxString selectedIncomeSource = IncomeSource.salary.obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;

  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  List<BudgetCategoryModel> get categories => _repo.categories.toList();
  List<SavingPocketModel> get pockets => _repo.pockets.toList();

  /// Pilihan efektif: jika belum dipilih / sudah tidak valid -> item pertama.
  String? get currentCategoryId {
    final list = categories;
    final id = selectedCategoryId.value;
    if (id != null && list.any((c) => c.id == id)) return id;
    return list.isEmpty ? null : list.first.id;
  }

  String? get currentPocketId {
    final list = pockets;
    final id = selectedPocketId.value;
    if (id != null && list.any((p) => p.id == id)) return id;
    return list.isEmpty ? null : list.first.id;
  }

  void setType(String type) => selectedType.value = type;

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final now = DateTime.now();
      selectedDate.value =
          DateTime(picked.year, picked.month, picked.day, now.hour, now.minute);
    }
  }

  Future<void> submit() async {
    final type = selectedType.value;
    final amount = RupiahInputFormatter.parse(amountController.text);

    String? targetId;
    if (type == TransactionType.expense) {
      targetId = currentCategoryId;
    } else if (type == TransactionType.saving) {
      targetId = currentPocketId;
    } else {
      targetId = selectedIncomeSource.value;
    }

    if (targetId == null) {
      _showError('Pilihan belum tersedia',
          'Tambahkan kantong tabungan terlebih dahulu.');
      return;
    }
    if (amount <= 0) {
      _showError('Nominal belum diisi', 'Masukkan nominal lebih dari 0.');
      return;
    }

    final date = selectedDate.value;
    final tx = TransactionModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      amount: amount,
      targetId: targetId,
      note: noteController.text.trim(),
      date: date,
    );
    await _repo.addTransaction(tx);

    amountController.clear();
    noteController.clear();
    selectedDate.value = DateTime.now();

    var message = '${CurrencyFormatter.format(amount)} tercatat.';
    if (type == TransactionType.expense) {
      final category = _repo.categories.firstWhere((c) => c.id == targetId);
      final spent =
          _repo.spentForCategory(targetId, CurrencyFormatter.monthKey(date));
      if (spent > category.limit) {
        message += ' ⚠ Pos "${category.name}" melebihi kuota bulan ini.';
      }
    }
    Get.snackbar(
      'Berhasil',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  void _showError(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      backgroundColor: Colors.red.shade100,
    );
  }

  @override
  void onClose() {
    amountController.dispose();
    noteController.dispose();
    super.onClose();
  }
}
