import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/constants/category_palette.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/budget_category_model.dart';
import '../controllers/expense_controller.dart';

/// Kelola pos: tambah, ubah, hapus, dan urutkan (seret gagang di kanan).
class ManageCategoriesView extends GetView<ExpenseController> {
  const ManageCategoriesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Pos Pengeluaran')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.addCategory,
        icon: const Icon(Icons.add),
        label: const Text('Pos Baru'),
      ),
      body: Obx(() {
        final categories = controller.categories;
        if (categories.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 64,
                    color: context.onSurfaceVariant.withOpacity(0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada pos pengeluaran',
                    style: textTheme.titleMedium?.copyWith(color: context.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tambahkan pos pertama untuk memulai',
                    style: textTheme.bodyMedium?.copyWith(color: context.onSurfaceVariant.withOpacity(0.7)),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: controller.addCategory,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Pos'),
                  ),
                ],
              ),
            ),
          );
        }
        return ReorderableListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          buildDefaultDragHandles: false,
          onReorder: controller.reorderCategories,
          children: [
            for (var i = 0; i < categories.length; i++)
              _CategoryManageTile(
                key: ValueKey<String>(categories[i].id),
                category: categories[i],
                index: i,
                onTap: () => controller.editCategory(categories[i]),
                onDelete: () => controller.deleteCategory(categories[i]),
              ),
          ],
        );
      }),
    );
  }
}

class _CategoryManageTile extends StatelessWidget {
  final BudgetCategoryModel category;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _CategoryManageTile({
    Key? key,
    required this.category,
    required this.index,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = Color(category.colorValue);
    final icon = CategoryPalette.iconFor(category.iconKey);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withOpacity(0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color,
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kuota ${CurrencyFormatter.format(category.limit)}',
                      style: textTheme.bodyMedium?.copyWith(color: context.onSurfaceVariant),
                    ),
                    if (category.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        category.subtitle,
                        style: textTheme.bodySmall?.copyWith(color: context.onSurfaceVariant.withOpacity(0.7)),
                      ),
                    ],
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Hapus pos',
                    icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error, size: 22),
                    onPressed: onDelete,
                    style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.errorContainer,
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ReorderableDragStartListener(
                    index: index,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.drag_handle, color: context.onSurfaceVariant, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}