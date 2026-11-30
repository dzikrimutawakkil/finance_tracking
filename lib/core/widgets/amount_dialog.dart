import 'package:flutter/material.dart';

import '../utils/currency_formatter.dart';

/// Dialog input nominal. Mengembalikan `int` (atau null jika dibatalkan).
class AmountDialog extends StatefulWidget {
  final String title;
  final String label;
  final int initialValue;

  const AmountDialog({
    Key? key,
    required this.title,
    required this.label,
    this.initialValue = 0,
  }) : super(key: key);

  @override
  State<AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<AmountDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialValue > 0
          ? CurrencyFormatter.plain(widget.initialValue)
          : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = RupiahInputFormatter.parse(_controller.text);
    if (value <= 0) {
      setState(() => _error = 'Nominal harus lebih dari 0');
      return;
    }
    Navigator.of(context).pop<int>(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: rupiahInputFormatters(),
        decoration: InputDecoration(
          labelText: widget.label,
          prefixText: 'Rp ',
          errorText: _error,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
