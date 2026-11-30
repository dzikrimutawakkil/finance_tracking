import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/amount_dialog.dart';
import '../../../data/models/saving_pocket_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/finance_repository.dart';
import '../views/widgets/pocket_form_dialog.dart';

class SavingsController extends GetxController {
  final FinanceRepository _repo = Get.find<FinanceRepository>();

  List<SavingPocketModel> get pockets => _repo.pockets.toList();

  int get totalIncome => _repo.totalByType(TransactionType.income);
  int get totalExpense => _repo.totalByType(TransactionType.expense);
  int get totalSaving => _repo.totalByType(TransactionType.saving);

  /// Pemasukan - Pengeluaran - Spare Tabungan.
  int get unallocated => totalIncome - totalExpense - totalSaving;

  Future<void> addPocket() async {
    final result = await Get.dialog<PocketFormResult>(
      const PocketFormDialog(title: 'Kantong Tabungan Baru'),
    );
    if (result != null) {
      await _repo.addPocket(result.name, result.target);
    }
  }

  Future<void> editTarget(SavingPocketModel pocket) async {
    final value = await Get.dialog<int>(
      AmountDialog(
        title: 'Ubah target ${pocket.name}',
        label: 'Target nominal',
        initialValue: pocket.target,
      ),
    );
    if (value != null) {
      await _repo.updatePocketTarget(pocket.id, value);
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
}
