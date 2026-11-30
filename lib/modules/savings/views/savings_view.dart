import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/currency_formatter.dart';
import '../controllers/savings_controller.dart';
import 'widgets/saving_pocket_card.dart';

class SavingsView extends GetView<SavingsController> {
  const SavingsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tabungan / Spare')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.addPocket,
        icon: const Icon(Icons.add),
        label: const Text('Kantong Baru'),
      ),
      body: Obx(() {
        final pockets = controller.pockets;
        final income = controller.totalIncome;
        final expense = controller.totalExpense;
        final saving = controller.totalSaving;
        final unallocated = controller.unallocated;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            _UnallocatedCard(
              unallocated: unallocated,
              income: income,
              expense: expense,
              saving: saving,
            ),
            const SizedBox(height: 20),
            Text(
              'Kantong Tabungan',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (pockets.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text('Belum ada kantong tabungan. Tambahkan satu!'),
                ),
              ),
            for (final p in pockets)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SavingPocketCard(
                  pocket: p,
                  onEditTarget: () => controller.editTarget(p),
                  onDelete: () => controller.deletePocket(p),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _UnallocatedCard extends StatelessWidget {
  final int unallocated;
  final int income;
  final int expense;
  final int saving;

  const _UnallocatedCard({
    Key? key,
    required this.unallocated,
    required this.income,
    required this.expense,
    required this.saving,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final negative = unallocated < 0;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: negative ? Colors.red.shade50 : scheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: negative ? Colors.red : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sisa Kas Belum Dialokasikan', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Text(
              CurrencyFormatter.format(unallocated),
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: negative ? Colors.red.shade700 : null,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pemasukan ${CurrencyFormatter.format(income)}  −  '
              'Pengeluaran ${CurrencyFormatter.format(expense)}  −  '
              'Spare ${CurrencyFormatter.format(saving)}',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
