import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../controllers/savings_controller.dart';

class QuickSaveResult {
  final int amount;
  final String note;

  const QuickSaveResult(this.amount, this.note);
}

/// Dialog input tabungan cepat langsung dari kartu kantong.
class QuickSaveDialog extends StatefulWidget {
  final String pocketName;
  final Color color;
  final int balance;
  final int target;
  final int remaining;

  const QuickSaveDialog({
    Key? key,
    required this.pocketName,
    required this.color,
    required this.balance,
    required this.target,
    required this.remaining,
  }) : super(key: key);

  @override
  State<QuickSaveDialog> createState() => _QuickSaveDialogState();
}

class _QuickSaveDialogState extends State<QuickSaveDialog> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _error;
  final SavingsController _controller = Get.find<SavingsController>();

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
    Navigator.of(context).pop<QuickSaveResult>(
      QuickSaveResult(amount, _noteController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isComplete = widget.remaining <= 0;
    final progressPercent = widget.target > 0
        ? ((widget.balance / widget.target) * 100).round()
        : 0;

    return Obx(() {
      final hide = _controller.hideAmounts;

      return AlertDialog(
        title: Text('Tabung: ${widget.pocketName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isComplete
                            ? 'Target tercapai! 🎉'
                            : 'Sisa ${CurrencyFormatter.format(widget.remaining, hide: hide)} (${100 - progressPercent}%)',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isComplete ? Colors.green.shade700 : widget.color,
                        ),
                      ),
                      Text(
                        'Saldo: ${CurrencyFormatter.format(widget.balance, hide: hide)} / ${CurrencyFormatter.format(widget.target, hide: hide)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: widget.color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$progressPercent%',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: widget.color,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: rupiahInputFormatters(),
              decoration: InputDecoration(
                labelText: 'Nominal tabungan',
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
    });
  }
}