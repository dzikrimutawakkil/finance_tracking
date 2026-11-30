import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/saving_pocket_model.dart';

class SavingPocketCard extends StatelessWidget {
  final SavingPocketModel pocket;
  final VoidCallback onEditTarget;
  final VoidCallback onDelete;

  const SavingPocketCard({
    Key? key,
    required this.pocket,
    required this.onEditTarget,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final ratio = pocket.progress;
    final percent = (ratio * 100).round();
    final done = pocket.target > 0 && pocket.balance >= pocket.target;
    final Color accent = done ? Colors.green.shade700 : scheme.primary;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outline.withOpacity(0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onEditTarget,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(done ? Icons.check_circle : Icons.savings, color: accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      pocket.name,
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: accent),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') onEditTarget();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Text('Ubah target'),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Hapus kantong'),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: ratio.clamp(0.0, 1.0).toDouble(),
                        minHeight: 8,
                        color: accent,
                        backgroundColor: accent.withOpacity(0.15),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          CurrencyFormatter.format(pocket.balance),
                          style: textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'target ${CurrencyFormatter.format(pocket.target)}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
