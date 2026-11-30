import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';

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
    final over = widget.remaining < 0;
    return AlertDialog(
      title: Text('Catat: ${widget.categoryName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            over
                ? 'Sudah melebihi kuota ${CurrencyFormatter.format(-widget.remaining)}'
                : 'Sisa kuota ${CurrencyFormatter.format(widget.remaining)}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: over ? Colors.red.shade700 : widget.color,
            ),
          ),
          const SizedBox(height: 12),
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
              border: const OutlineInputBorder(),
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
              border: OutlineInputBorder(),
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
  }
}
