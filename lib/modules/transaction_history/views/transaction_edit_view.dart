import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/transaction_model.dart';
import '../controllers/transaction_edit_controller.dart';
import '../controllers/transaction_history_controller.dart';

class TransactionEditView extends GetView<TransactionEditController> {
  const TransactionEditView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ubah Transaksi'),
        actions: [
          Obx(() => IconButton(
            tooltip: controller.hideAmounts ? 'Tampilkan nominal' : 'Sembunyikan nominal',
            icon: Icon(controller.hideAmounts ? Icons.visibility_off : Icons.visibility),
            onPressed: () => Get.find<TransactionHistoryController>().toggleHideAmounts(),
          )),
        ],
      ),
      body: Obx(() {
        final type = controller.selectedType.value;
        final date = controller.selectedDate.value;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Type selector with better visual design
            _TypeSelector(currentType: type, onChanged: controller.setType),
            const SizedBox(height: 24),
            _buildTargetField(type),
            const SizedBox(height: 16),
            TextField(
              controller: controller.amountController,
              keyboardType: TextInputType.number,
              inputFormatters: rupiahInputFormatters(),
              decoration: InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                hintText: controller.hideAmounts ? '••••••' : 'Masukkan nominal',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller.noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Tambahkan catatan...',
              ),
            ),
            const SizedBox(height: 16),
            _DatePickerTile(
              date: date,
              onTap: () => controller.pickDate(context),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: controller.submit,
                icon: const Icon(Icons.save, size: 20),
                label: const Text('Simpan Perubahan', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTargetField(String type) {
    if (type == TransactionType.expense) {
      final categories = controller.categories;
      return _DropdownField(
        label: 'Pos pengeluaran',
        value: controller.currentCategoryId,
        items: {for (final c in categories) c.id: c.name},
        onChanged: (v) => controller.selectedCategoryId.value = v,
        emptyMessage: 'Belum ada pos. Buat dulu di menu Kelola.',
      );
    }

    if (type == TransactionType.saving) {
      final pockets = controller.pockets;
      if (pockets.isEmpty) {
        return const _EmptyStateCard(
          icon: Icons.savings_outlined,
          title: 'Belum ada kantong tabungan',
          message: 'Buat kantong baru di menu Tabungan > Kelola',
        );
      }
      return _DropdownField(
        label: 'Kantong tabungan',
        value: controller.currentPocketId,
        items: {for (final p in pockets) p.id: p.name},
        onChanged: (v) => controller.selectedPocketId.value = v,
        emptyMessage: 'Belum ada kantong. Buat dulu di menu Tabungan.',
      );
    }

    return _DropdownField(
      label: 'Sumber pemasukan',
      value: controller.selectedIncomeSource.value,
      items: IncomeSource.labels,
      onChanged: (v) {
        if (v != null) controller.selectedIncomeSource.value = v;
      },
    );
  }
}

class _TypeSelector extends StatelessWidget {
  final String currentType;
  final ValueChanged<String> onChanged;

  const _TypeSelector({
    Key? key,
    required this.currentType,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final types = [
      _TypeOption(
        value: TransactionType.expense,
        label: 'Pengeluaran',
        icon: Icons.arrow_upward_rounded,
        color: context.expenseColor,
      ),
      _TypeOption(
        value: TransactionType.saving,
        label: 'Spare',
        icon: Icons.savings_rounded,
        color: context.savingColor,
      ),
      _TypeOption(
        value: TransactionType.income,
        label: 'Pemasukan',
        icon: Icons.arrow_downward_rounded,
        color: context.incomeColor,
      ),
    ];

    return Row(
      children: types.map((option) {
        final isSelected = currentType == option.value;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              onTap: () => onChanged(option.value),
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                decoration: BoxDecoration(
                  color: isSelected ? option.color : context.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? option.color : context.outlineVariant,
                    width: isSelected ? 0 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: option.color.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      option.icon,
                      size: 24,
                      color: isSelected ? Colors.white : option.color,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      option.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : option.color,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _TypeOption {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _TypeOption({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final Map<String, String> items;
  final ValueChanged<String?> onChanged;
  final String? emptyMessage;

  const _DropdownField({
    Key? key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.emptyMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty && emptyMessage != null) {
      return _EmptyStateCard(
        icon: Icons.category_outlined,
        title: label,
        message: emptyMessage!,
      );
    }

    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
          icon: Icon(Icons.keyboard_arrow_down, color: context.onSurfaceVariant),
          selectedItemBuilder: (context) => items.entries
              .map((e) => Text(e.value, overflow: TextOverflow.ellipsis))
              .toList(),
        ),
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DatePickerTile({
    Key? key,
    required this.date,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: context.outlineVariant),
          borderRadius: BorderRadius.circular(12),
          color: context.surfaceContainerHighest.withOpacity(0.3),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.event_rounded, color: Theme.of(context).primaryColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tanggal transaksi',
                    style: textTheme.bodySmall?.copyWith(color: context.onSurfaceVariant),
                  ),
                  Text(
                    CurrencyFormatter.dateLabel(date),
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: context.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyStateCard({
    Key? key,
    required this.icon,
    required this.title,
    required this.message,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: context.onSurfaceVariant.withOpacity(0.5)),
          const SizedBox(height: 12),
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: textTheme.bodySmall?.copyWith(color: context.onSurfaceVariant.withOpacity(0.7)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}