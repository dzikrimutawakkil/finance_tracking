import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/saving_pocket_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/finance_repository.dart';
import '../views/widgets/pocket_form_dialog.dart';
import '../views/widgets/quick_save_dialog.dart';
import '../views/manage_pockets_view.dart';

class SavingsController extends GetxController {
  final FinanceRepository _repo = Get.find<FinanceRepository>();

  List<SavingPocketModel> get pockets => _repo.pockets.toList();

  int get totalIncome => _repo.totalByType(TransactionType.income);
  int get totalExpense => _repo.totalByType(TransactionType.expense);
  int get totalSaving => _repo.totalByType(TransactionType.saving);

  /// Pemasukan - Pengeluaran - Spare Tabungan.
  int get unallocated => totalIncome - totalExpense - totalSaving;

  // Settings
  bool get hideAmounts => _repo.hideAmounts.value;
  void toggleHideAmounts() => _repo.setHideAmounts(!_repo.hideAmounts.value);

  // ------------------------------------------------------- kelola kantong
  void openManage() => Get.to<void>(() => const ManagePocketsView());

  Future<void> addPocket() async {
    final result = await Get.dialog<PocketFormResult>(
      const PocketFormDialog(title: 'Kantong Tabungan Baru'),
    );
    if (result != null) {
      await _repo.addPocket(result.name, result.target, result.colorValue, result.iconKey);
    }
  }

  Future<void> editPocket(SavingPocketModel pocket) async {
    final result = await Get.dialog<PocketFormResult>(
      PocketFormDialog(
        title: 'Ubah Kantong',
        initialName: pocket.name,
        initialTarget: pocket.target,
        initialColorValue: pocket.colorValue,
        initialIconKey: pocket.iconKey,
      ),
    );
    if (result != null) {
      await _repo.updatePocket(
        pocket.copyWith(
          name: result.name,
          target: result.target,
          colorValue: result.colorValue,
          iconKey: result.iconKey,
        ),
      );
    }
  }

  Future<void> deletePocket(SavingPocketModel pocket) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus kantong?'),
        content: Text(
          '"${pocket.name}" akan dihapus. Saldo di dalamnya kembali menjadi '
          'sisa kas yang belum dialokasikan.',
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
      await _repo.deletePocket(pocket.id);
    }
  }

  // ------------------------------------------------------- input cepat
  Future<void> quickSave(SavingPocketModel pocket) async {
    final result = await Get.dialog<QuickSaveResult>(
      QuickSaveDialog(
        pocketName: pocket.name,
        color: Color(pocket.colorValue),
        balance: pocket.balance,
        target: pocket.target,
        remaining: pocket.target - pocket.balance,
      ),
    );
    if (result == null) return;

    final now = DateTime.now();
    final tx = TransactionModel(
      id: now.microsecondsSinceEpoch.toString(),
      type: TransactionType.saving,
      amount: result.amount,
      targetId: pocket.id,
      note: result.note,
      date: now,
    );
    await _repo.addTransaction(tx);

    var message = '${CurrencyFormatter.format(result.amount)} ditabung ke ${pocket.name}.';
    final newBalance = pocket.balance + result.amount;
    if (newBalance >= pocket.target) {
      message += ' 🎉 Target tercapai!';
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

  // ----------------------------------------------------------- reorder
  Future<void> reorderPockets(int oldIndex, int newIndex) async {
    await _repo.reorderPockets(oldIndex, newIndex);
  }

  // ----------------------------------------------------------- lihat riwayat transaksi per kantong
  Future<void> viewPocketTransactions(SavingPocketModel pocket) async {
    // Push full-screen history view with pocket filter as arguments
    await Get.toNamed(
      '/transaction-history',
      arguments: {
        'pocketId': pocket.id,
      },
    );
  }
}
