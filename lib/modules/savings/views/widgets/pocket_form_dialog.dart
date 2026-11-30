import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';

class PocketFormResult {
  final String name;
  final int target;

  const PocketFormResult(this.name, this.target);
}

/// Dialog tambah kantong tabungan (nama + target nominal).
class PocketFormDialog extends StatefulWidget {
  final String title;

  const PocketFormDialog({Key? key, required this.title}) : super(key: key);

  @override
  State<PocketFormDialog> createState() => _PocketFormDialogState();
}

class _PocketFormDialogState extends State<PocketFormDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  String? _nameError;
  String? _targetError;

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final target = RupiahInputFormatter.parse(_targetController.text);
    setState(() {
      _nameError = name.isEmpty ? 'Nama wajib diisi' : null;
      _targetError = target <= 0 ? 'Target harus lebih dari 0' : null;
    });
    if (_nameError == null && _targetError == null) {
      Navigator.of(context).pop<PocketFormResult>(PocketFormResult(name, target));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Nama kantong',
              errorText: _nameError,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _targetController,
            keyboardType: TextInputType.number,
            inputFormatters: rupiahInputFormatters(),
            decoration: InputDecoration(
              labelText: 'Target nominal',
              prefixText: 'Rp ',
              errorText: _targetError,
              border: const OutlineInputBorder(),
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
