import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../app/theme/app_theme.dart';
import '../../../../core/constants/category_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/budget_category_model.dart';
import '../../controllers/expense_controller.dart';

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
  final ExpenseController _controller = Get.find<ExpenseController>();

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
    final textTheme = Theme.of(context).textTheme;
    final selectedColor = Color(_colorValue);

    return Obx(() {
      final hide = _controller.hideAmounts;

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
                    hintText: 'Mis. Makanan, Transport, Hiburan',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _limitController,
                  keyboardType: TextInputType.number,
                  inputFormatters: rupiahInputFormatters(),
                  decoration: InputDecoration(
                    labelText: 'Kuota bulanan',
                    prefixText: 'Rp ',
                    errorText: _limitError,
                    hintText: hide ? '••••••' : 'Mis. 2000000',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _subtitleController,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan (opsional)',
                    hintText: 'Mis. Belanja harian, ongkos angkot, dll',
                  ),
                ),
                const SizedBox(height: 20),
                Text('Warna', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final c in CategoryPalette.colors)
                      GestureDetector(
                        onTap: () => setState(() => _colorValue = c.value),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _colorValue == c.value ? Colors.white : Colors.transparent,
                              width: 4,
                            ),
                            boxShadow: _colorValue == c.value
                                ? [BoxShadow(color: c.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)]
                                : [],
                          ),
                          child: _colorValue == c.value
                              ? const Icon(Icons.check, color: Colors.white, size: 22)
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Ikon', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final entry in CategoryPalette.icons.entries)
                      GestureDetector(
                        onTap: () => setState(() => _iconKey = entry.key),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _iconKey == entry.key
                                ? selectedColor.withOpacity(0.15)
                                : context.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _iconKey == entry.key
                                  ? selectedColor
                                  : context.outlineVariant,
                              width: _iconKey == entry.key ? 2.5 : 1.5,
                            ),
                          ),
                          child: Icon(
                            entry.value,
                            color: _iconKey == entry.key
                                ? selectedColor
                                : context.onSurfaceVariant,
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
    });
  }
}