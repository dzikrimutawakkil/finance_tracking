import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/transaction_model.dart';
import '../controllers/transaction_input_controller.dart';

class TransactionInputView extends GetView<TransactionInputController> {
  const TransactionInputView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input Transaksi')),
      body: Obx(() {
        final type = controller.selectedType.value;
        final date = controller.selectedDate.value;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                _typeChip(type, TransactionType.expense, 'Pengeluaran'),
                const SizedBox(width: 8),
                _typeChip(type, TransactionType.saving, 'Spare'),
                const SizedBox(width: 8),
                _typeChip(type, TransactionType.income, 'Pemasukan'),
              ],
            ),
            const SizedBox(height: 20),
            _buildTargetField(type),
            const SizedBox(height: 16),
            TextField(
              controller: controller.amountController,
              keyboardType: TextInputType.number,
              inputFormatters: rupiahInputFormatters(),
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller.noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: BorderSide(color: Colors.grey.shade500),
              ),
              leading: const Icon(Icons.event),
              title: Text(CurrencyFormatter.dateLabel(date)),
              subtitle: const Text('Tanggal transaksi'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => controller.pickDate(context),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: controller.submit,
                icon: const Icon(Icons.check),
                label: const Text('Simpan Transaksi'),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _typeChip(String current, String value, String label) {
    return Expanded(
      child: ChoiceChip(
        label: Text(label),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        selected: current == value,
        onSelected: (_) => controller.setType(value),
      ),
    );
  }

  Widget _buildTargetField(String type) {
    if (type == TransactionType.expense) {
      final categories = controller.categories;
      return _dropdown(
        label: 'Pos pengeluaran',
        value: controller.currentCategoryId,
        items: {for (final c in categories) c.id: c.name},
        onChanged: (v) => controller.selectedCategoryId.value = v,
      );
    }

    if (type == TransactionType.saving) {
      final pockets = controller.pockets;
      if (pockets.isEmpty) {
        return const InputDecorator(
          decoration: InputDecoration(
            labelText: 'Kantong tabungan',
            border: OutlineInputBorder(),
          ),
          child: Text('Belum ada kantong. Buat dulu di menu Tabungan.'),
        );
      }
      return _dropdown(
        label: 'Kantong tabungan',
        value: controller.currentPocketId,
        items: {for (final p in pockets) p.id: p.name},
        onChanged: (v) => controller.selectedPocketId.value = v,
      );
    }

    return _dropdown(
      label: 'Sumber pemasukan',
      value: controller.selectedIncomeSource.value,
      items: IncomeSource.labels,
      onChanged: (v) {
        if (v != null) controller.selectedIncomeSource.value = v;
      },
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required Map<String, String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          items: items.entries
              .map((e) => DropdownMenuItem<String>(
                    value: e.key,
                    child: Text(e.value, overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
