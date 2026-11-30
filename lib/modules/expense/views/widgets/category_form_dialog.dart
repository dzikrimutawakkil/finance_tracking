import 'package:flutter/material.dart';

import '../../../../core/constants/category_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/budget_category_model.dart';

class CategoryFormResult {
  final String name;
  final String subtitle;
  final int limit;
  final String iconKey;
  final int colorValue;

  const CategoryFormResult({
    required this.name,
    required this.subtitle,
    required this.limit,
    required this.iconKey,
    required this.colorValue,
  });
}

/// Dialog tambah / ubah pos pengeluaran (nama, kuota, keterangan, warna, ikon).
class CategoryFormDialog extends StatefulWidget {
  final String title;
  final BudgetCategoryModel? initial;
  final int defaultColorValue;

  const CategoryFormDialog({
    Key? key,
    required this.title,
    required this.defaultColorValue,
    this.initial,
  }) : super(key: key);

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _limitController;
  late final TextEditingController _subtitleController;
  late int _colorValue;
  late String _iconKey;
  String? _nameError;
  String? _limitError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _subtitleController = TextEditingController(text: initial?.subtitle ?? '');
    _limitController = TextEditingController(
      text: (initial != null && initial.limit > 0)
          ? CurrencyFormatter.plain(initial.limit)
          : '',
    );
    _colorValue = initial?.colorValue ?? widget.defaultColorValue;
    _iconKey = initial?.iconKey ?? 'default';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final limit = RupiahInputFormatter.parse(_limitController.text);
    setState(() {
      _nameError = name.isEmpty ? 'Nama wajib diisi' : null;
      _limitError = limit <= 0 ? 'Kuota harus lebih dari 0' : null;
    });
    if (_nameError != null || _limitError != null) return;

    Navigator.of(context).pop<CategoryFormResult>(
      CategoryFormResult(
        name: name,
        subtitle: _subtitleController.text.trim(),
        limit: limit,
        iconKey: _iconKey,
        colorValue: _colorValue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = Color(_colorValue);

    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                autofocus: widget.initial == null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Nama pos',
                  errorText: _nameError,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _limitController,
                keyboardType: TextInputType.number,
                inputFormatters: rupiahInputFormatters(),
                decoration: InputDecoration(
                  labelText: 'Kuota bulanan',
                  prefixText: 'Rp ',
                  errorText: _limitError,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _subtitleController,
                decoration: const InputDecoration(
                  labelText: 'Keterangan (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Warna',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in CategoryPalette.colors)
                    GestureDetector(
                      onTap: () => setState(() => _colorValue = c.value),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _colorValue == c.value
                                ? Colors.black87
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: _colorValue == c.value
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 18)
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Ikon',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in CategoryPalette.icons.entries)
                    GestureDetector(
                      onTap: () => setState(() => _iconKey = entry.key),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _iconKey == entry.key
                              ? selectedColor.withOpacity(0.18)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _iconKey == entry.key
                                ? selectedColor
                                : Colors.grey.shade300,
                            width: _iconKey == entry.key ? 2 : 1,
                          ),
                        ),
                        child: Icon(
                          entry.value,
                          color: _iconKey == entry.key
                              ? selectedColor
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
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
