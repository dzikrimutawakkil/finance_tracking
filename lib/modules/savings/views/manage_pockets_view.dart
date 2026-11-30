import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/category_palette.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/saving_pocket_model.dart';
import '../controllers/savings_controller.dart';

/// Kelola kantong: tambah, ubah, hapus, dan urutkan (seret gagang di kanan).
class ManagePocketsView extends GetView<SavingsController> {
  const ManagePocketsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kantong Tabungan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.addPocket,
        icon: const Icon(Icons.add),
        label: const Text('Kantong Baru'),
      ),
      body: Obx(() {
        final pockets = controller.pockets;
        if (pockets.isEmpty) {
          return const Center(child: Text('Belum ada kantong tabungan. Tambahkan satu!'));
        }
        return ReorderableListView(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
          buildDefaultDragHandles: false,
          onReorder: controller.reorderPockets,
          header: const Padding(
            padding: EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Text(
              'Ketuk kantong untuk mengubah. Seret gagang di kanan untuk mengurutkan.',
            ),
          ),
          children: [
            for (var i = 0; i < pockets.length; i++)
              Padding(
                key: ValueKey<String>(pockets[i].id),
                padding: const EdgeInsets.only(bottom: 8),
                child: _PocketManageTile(
                  pocket: pockets[i],
                  index: i,
                  onTap: () => controller.editPocket(pockets[i]),
                  onQuickSave: () => controller.quickSave(pockets[i]),
                  onDelete: () => controller.deletePocket(pockets[i]),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _PocketManageTile extends StatelessWidget {
  final SavingPocketModel pocket;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onQuickSave;
  final VoidCallback onDelete;

  const _PocketManageTile({
    Key? key,
    required this.pocket,
    required this.index,
    required this.onTap,
    required this.onQuickSave,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final color = Color(pocket.colorValue);
    final icon = CategoryPalette.iconFor(pocket.iconKey);
    final ratio = pocket.progress.clamp(0.0, 1.0);
    final percent = (ratio * 100).round();
    final done = pocket.target > 0 && pocket.balance >= pocket.target;
    final remaining = pocket.target - pocket.balance;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pocket.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 6,
                              color: done ? Colors.green.shade700 : color,
                              backgroundColor: color.withOpacity(0.15),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$percent%',
                          style: TextStyle(fontWeight: FontWeight.w700, color: done ? Colors.green.shade700 : color),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${CurrencyFormatter.format(pocket.balance)} / ${CurrencyFormatter.format(pocket.target)}'
                      '${done ? ' ✓' : '  •  Sisa ${CurrencyFormatter.format(remaining)}'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Tabung cepat',
                    icon: Icon(Icons.add_circle, color: color, size: 28),
                    onPressed: onQuickSave,
                  ),
                  IconButton(
                    tooltip: 'Hapus kantong',
                    icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                    onPressed: onDelete,
                  ),
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.drag_handle, color: Colors.grey),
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