import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../controllers/savings_controller.dart';
import 'widgets/saving_pocket_card.dart';

class SavingsView extends GetView<SavingsController> {
  const SavingsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tabungan / Spare'),
        actions: [
          Obx(() => IconButton(
            tooltip: controller.hideAmounts ? 'Tampilkan nominal' : 'Sembunyikan nominal',
            icon: Icon(controller.hideAmounts ? Icons.visibility_off : Icons.visibility),
            onPressed: controller.toggleHideAmounts,
          )),
          IconButton(
            tooltip: 'Kelola kantong',
            icon: const Icon(Icons.tune),
            onPressed: controller.openManage,
          ),
        ],
      ),
      body: Obx(() {
        final pockets = controller.pockets;
        final income = controller.totalIncome;
        final expense = controller.totalExpense;
        final saving = controller.totalSaving;
        final unallocated = controller.unallocated;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() => _UnallocatedCard(
                      unallocated: unallocated,
                      income: income,
                      expense: expense,
                      saving: saving,
                      hideAmounts: controller.hideAmounts,
                    )),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Text(
                          'Kantong Tabungan',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        if (pockets.isNotEmpty)
                          Text(
                            '${pockets.length} kantong',
                            style: textTheme.bodySmall?.copyWith(color: context.onSurfaceVariant),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tombol Tabung untuk input cepat. Ketuk kartu untuk ubah target.',
                      style: textTheme.bodySmall?.copyWith(color: context.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    if (pockets.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.savings_outlined,
                                size: 64,
                                color: context.onSurfaceVariant.withOpacity(0.4),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Belum ada kantong tabungan',
                                style: textTheme.titleMedium?.copyWith(
                                  color: context.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tambahkan kantong baru di menu Kelola',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: context.onSurfaceVariant.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    for (final p in pockets)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SavingPocketCard(
                          pocket: p,
                          onEditTarget: () => controller.editPocket(p),
                          onDelete: () => controller.deletePocket(p),
                          onQuickSave: () => controller.quickSave(p),
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _UnallocatedCard extends StatefulWidget {
  final int unallocated;
  final int income;
  final int expense;
  final int saving;
  final bool hideAmounts;

  const _UnallocatedCard({
    Key? key,
    required this.unallocated,
    required this.income,
    required this.expense,
    required this.saving,
    required this.hideAmounts,
  }) : super(key: key);

  @override
  State<_UnallocatedCard> createState() => _UnallocatedCardState();
}

class _UnallocatedCardState extends State<_UnallocatedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heightAnimation;
  late Animation<double> _rotationAnimation;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _heightAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _expanded = !_expanded;
      _expanded ? _controller.forward() : _controller.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final negative = widget.unallocated < 0;
    final cardColor = negative ? context.expenseContainer : context.savingContainer;
    final borderColor = negative ? context.expenseColor : context.savingColor;
    final accentColor = negative ? context.expenseColor : context.savingColor;
    final hide = widget.hideAmounts;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: borderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: _toggle,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Sisa Kas Belum Dialokasikan',
                          style: textTheme.titleSmall?.copyWith(color: context.onSurfaceVariant),
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _rotationAnimation,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _rotationAnimation.value * 3.14159,
                            child: Icon(
                              Icons.keyboard_arrow_down,
                              color: context.onSurfaceVariant,
                              size: 24,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.format(widget.unallocated, hide: hide),
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: negative ? context.expenseColor : accentColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizeTransition(
            sizeFactor: _heightAnimation,
            axisAlignment: -1.0,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(height: 1, color: borderColor.withOpacity(0.3)),
                  const SizedBox(height: 12),
                  _DetailRow(
                    label: 'Pemasukan',
                    value: widget.income,
                    color: context.incomeColor,
                    isPositive: true,
                    hide: hide,
                  ),
                  const SizedBox(height: 8),
                  _DetailRow(
                    label: 'Pengeluaran',
                    value: widget.expense,
                    color: context.expenseColor,
                    isPositive: false,
                    hide: hide,
                  ),
                  const SizedBox(height: 8),
                  _DetailRow(
                    label: 'Spare Tabungan',
                    value: widget.saving,
                    color: context.savingColor,
                    isPositive: false,
                    hide: hide,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final bool isPositive;
  final bool hide;

  const _DetailRow({
    Key? key,
    required this.label,
    required this.value,
    required this.color,
    required this.isPositive,
    this.hide = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sign = isPositive ? '+' : '−';

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Text(label, style: textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const Spacer(),
        Text(
          '$sign${CurrencyFormatter.format(value, hide: hide)}',
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}