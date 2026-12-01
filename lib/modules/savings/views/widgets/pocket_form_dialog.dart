import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../app/theme/app_theme.dart';
import '../../../../core/constants/category_palette.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../controllers/savings_controller.dart';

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
  final SavingsController _controller = Get.find<SavingsController>();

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
    final textTheme = Theme.of(context).textTheme;
    const colors = CategoryPalette.colors;
    const icons = CategoryPalette.icons;

    return Obx(() {
      final hide = _controller.hideAmounts;

      return AlertDialog(
        title: Text(widget.title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Nama kantong',
                  errorText: _nameError,
                  hintText: 'Mis. Darurat, Liburan, Gadget',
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
                  hintText: hide ? '••••••' : 'Mis. 5000000',
                ),
              ),
              const SizedBox(height: 20),
              Text('Warna Card', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: colors.map((color) {
                  final isSelected = color.value == _selectedColorValue;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColorValue = color.value),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: Colors.white, width: 4)
                            : Border.all(color: Colors.transparent),
                        boxShadow: isSelected
                            ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)]
                            : [],
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white, size: 22)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text('Ikon', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: icons.entries.map((entry) {
                  final isSelected = entry.key == _selectedIconKey;
                  final selectedColor = Color(_selectedColorValue);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIconKey = entry.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? selectedColor.withOpacity(0.15)
                            : context.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                        border: isSelected
                            ? Border.all(color: selectedColor, width: 2.5)
                            : Border.all(color: context.outlineVariant),
                      ),
                      child: Icon(
                        entry.value,
                        color: isSelected ? selectedColor : context.onSurfaceVariant,
                        size: 26,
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
    });
  }
}