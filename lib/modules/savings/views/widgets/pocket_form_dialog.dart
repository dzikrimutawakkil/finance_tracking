import 'package:flutter/material.dart';

import '../../../../core/constants/category_palette.dart';
import '../../../../core/utils/currency_formatter.dart';

class PocketFormResult {
  final String name;
  final int target;
  final int colorValue;
  final String iconKey;

  const PocketFormResult(this.name, this.target, this.colorValue, this.iconKey);
}

/// Dialog tambah/ubah kantong tabungan (nama + target + warna + ikon).
class PocketFormDialog extends StatefulWidget {
  final String title;
  final String? initialName;
  final int? initialTarget;
  final int? initialColorValue;
  final String? initialIconKey;

  const PocketFormDialog({
    Key? key,
    required this.title,
    this.initialName,
    this.initialTarget,
    this.initialColorValue,
    this.initialIconKey,
  }) : super(key: key);

  @override
  State<PocketFormDialog> createState() => _PocketFormDialogState();
}

class _PocketFormDialogState extends State<PocketFormDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  String? _nameError;
  String? _targetError;

  late int _selectedColorValue;
  late String _selectedIconKey;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName ?? '';
    _targetController.text = widget.initialTarget != null
        ? CurrencyFormatter.format(widget.initialTarget!)
        : '';
    _selectedColorValue = widget.initialColorValue ?? 0xFF1E88E5;
    _selectedIconKey = widget.initialIconKey ?? 'savings';
  }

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
      Navigator.of(context).pop<PocketFormResult>(
        PocketFormResult(name, target, _selectedColorValue, _selectedIconKey)
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = CategoryPalette.colors;
    final icons = CategoryPalette.icons;

    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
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
            const SizedBox(height: 16),
            Text('Warna Card', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: colors.map((color) {
                final isSelected = color.value == _selectedColorValue;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColorValue = color.value),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: Colors.white, width: 3)
                          : Border.all(color: Colors.transparent),
                      boxShadow: isSelected
                          ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8, spreadRadius: 2)]
                          : [],
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text('Ikon', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: icons.entries.map((entry) {
                final isSelected = entry.key == _selectedIconKey;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIconKey = entry.key),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Color(_selectedColorValue).withOpacity(0.2)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(color: Color(_selectedColorValue), width: 2)
                          : Border.all(color: Colors.transparent),
                    ),
                    child: Icon(
                      entry.value,
                      color: isSelected ? Color(_selectedColorValue) : Colors.grey.shade600,
                      size: 24,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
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
