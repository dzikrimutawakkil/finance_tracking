import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/category_palette.dart';
import '../../../core/utils/currency_formatter.dart';
import '../controllers/expense_controller.dart';

/// Kelola pos: tambah, ubah, hapus, dan urutkan (seret gagang di kanan).
class ManageCategoriesView extends GetView<ExpenseController> {
  const ManageCategoriesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
          return const Center(child: Text('Belum ada pos. Tambahkan satu!'));
        }
        return ReorderableListView(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
          buildDefaultDragHandles: false,
          onReorder: controller.reorderCategories,
          header: const Padding(
            padding: EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Text(
              'Ketuk pos untuk mengubah. Seret gagang di kanan untuk mengurutkan.',
            ),
          ),
          children: [
            for (var i = 0; i < categories.length; i++)
              ListTile(
                key: ValueKey<String>(categories[i].id),
                leading: CircleAvatar(
                  backgroundColor: Color(categories[i].colorValue),
                  child: Icon(
                    CategoryPalette.iconFor(categories[i].iconKey),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                title: Text(categories[i].name),
                subtitle: Text(
                  'Kuota ${CurrencyFormatter.format(categories[i].limit)}',
                ),
                onTap: () => controller.editCategory(categories[i]),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Hapus pos',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          controller.deleteCategory(categories[i]),
                    ),
                    ReorderableDragStartListener(
                      index: i,
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(Icons.drag_handle),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }
}
