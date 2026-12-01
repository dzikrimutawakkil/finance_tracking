import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/constants/category_palette.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/saving_pocket_model.dart';
import '../controllers/savings_controller.dart';

/// Kelola kantong: tambah, ubah, hapus, dan urutkan (seret gagang di kanan).
class ManagePocketsView extends GetView<SavingsController> {
  const ManagePocketsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.savings_outlined,
                    size: 64,
                    color: context.onSurfaceVariant.withOpacity(0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada kantong tabungan',
                    style: textTheme.titleMedium?.copyWith(color: context.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tambahkan kantong pertama untuk memulai',
                    style: textTheme.bodyMedium?.copyWith(color: context.onSurfaceVariant.withOpacity(0.7)),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: controller.addPocket,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Kantong'),
                  ),
                ],
              ),
            ),
          );
        }
        return ReorderableListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          buildDefaultDragHandles: false,
          onReorder: controller.reorderPockets,
          children: [
            for (var i = 0; i < pockets.length; i++)
              Padding(
                key: ValueKey<String>(pockets[i].id),
                padding: const EdgeInsets.only(bottom: 12),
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
    final textTheme = Theme.of(context).textTheme;
    final controller = Get.find<SavingsController>();
    final color = Color(pocket.colorValue);
    final icon = CategoryPalette.iconFor(pocket.iconKey);
    final ratio = pocket.progress.clamp(0.0, 1.0);
    final percent = (ratio * 100).round();
    final done = pocket.target > 0 && pocket.balance >= pocket.target;
    final remaining = pocket.target - pocket.balance;

    return Obx(() {
      final hide = controller.hideAmounts;

      return Card(
        elevation: 0,
        margin: EdgeInsets.zero,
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
                        pocket.name,
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 6,
                                color: done ? context.incomeColor : color,
                                backgroundColor: color.withOpacity(0.15),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$percent%',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: done ? context.incomeColor : color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${CurrencyFormatter.format(pocket.balance, hide: hide)} / ${CurrencyFormatter.format(pocket.target, hide: hide)}'
                        '${done ? ' ✓' : '  •  Sisa ${CurrencyFormatter.format(remaining, hide: hide)}'}',
                        style: textTheme.bodySmall?.copyWith(color: context.onSurfaceVariant),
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
                      style: IconButton.styleFrom(
                        backgroundColor: color.withOpacity(0.1),
                      ),
                    ),
                    const SizedBox(height: 8),
                    IconButton(
                      tooltip: 'Hapus kantong',
                      icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error, size: 22),
                      onPressed: onDelete,
                      style: IconButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.errorContainer,
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 8),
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
    });
  }
}