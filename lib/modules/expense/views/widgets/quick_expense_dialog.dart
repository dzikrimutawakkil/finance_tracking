import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../controllers/expense_controller.dart';

class QuickExpenseResult {
  final int amount;
  final String note;

  const QuickExpenseResult(this.amount, this.note);
}

/// Dialog input pengeluaran cepat langsung dari kartu pos.
class QuickExpenseDialog extends StatefulWidget {
  final String categoryName;
  final Color color;
  final int remaining; // sisa kuota (bisa negatif)

  const QuickExpenseDialog({
    Key? key,
    required this.categoryName,
    required this.color,
    required this.remaining,
  }) : super(key: key);

  @override
  State<QuickExpenseDialog> createState() => _QuickExpenseDialogState();
}

class _QuickExpenseDialogState extends State<QuickExpenseDialog> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _error;
  final ExpenseController _controller = Get.find<ExpenseController>();

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = RupiahInputFormatter.parse(_amountController.text);
    if (amount <= 0) {
      setState(() => _error = 'Nominal harus lebih dari 0');
      return;
    }
    Navigator.of(context).pop<QuickExpenseResult>(
      QuickExpenseResult(amount, _noteController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final over = widget.remaining < 0;
    final accentColor = over ? context.expenseColor : widget.color;

    return Obx(() {
      final hide = _controller.hideAmounts;

      return AlertDialog(
        title: Text('Catat: ${widget.categoryName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: over ? context.expenseContainer : accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: over ? context.expenseColor : accentColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    over ? Icons.warning_amber_rounded : Icons.info_outline,
                    color: accentColor,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      over
                          ? 'Sudah melebihi kuota ${CurrencyFormatter.format(-widget.remaining, hide: hide)}'
                          : 'Sisa kuota ${CurrencyFormatter.format(widget.remaining, hide: hide)}',
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: over ? context.expenseColor : accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: rupiahInputFormatters(),
              decoration: InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(onPressed: _submit, child: const Text('Simpan')),
        ],
      );
    });
  }
}