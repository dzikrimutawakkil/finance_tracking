import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/currency_formatter.dart';
import '../controllers/expense_controller.dart';
import 'widgets/budget_category_card.dart';

class ExpenseView extends GetView<ExpenseController> {
  const ExpenseView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengeluaran Bulanan'),
        actions: [
          IconButton(
            tooltip: 'Kelola pos',
            icon: const Icon(Icons.tune),
            onPressed: controller.openManage,
          ),
        ],
      ),
      body: Obx(() {
        final categories = controller.categories;
        final monthLabel = controller.monthLabel;
        final totalSpent = controller.totalSpent;
        final totalLimit = controller.totalLimit;
        final monthKey = controller.monthKey;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _MonthSelector(
              label: monthLabel,
              onPrevious: controller.previousMonth,
              onNext: controller.nextMonth,
            ),
            const SizedBox(height: 8),
            _AnimatedTotalSummaryCard(
              monthKey: monthKey,
              spent: totalSpent,
              limit: totalLimit,
            ),
            const SizedBox(height: 20),
            Text(
              'Pos Pengeluaran',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Tombol Catat untuk input cepat. Ketuk kartu untuk ubah kuota.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            // Sequential animation: old fades out completely, then new fades in
            _AnimatedCategoryList(
              monthKey: monthKey,
              categories: categories,
              controller: controller,
            ),
          ],
        );
      }),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _MonthSelector({
    Key? key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Bulan sebelumnya',
        ),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        IconButton(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
          tooltip: 'Bulan berikutnya',
        ),
      ],
    );
  }
}

// ============================================================
// Animated Total Summary Card - Sequential fade like category list
// ============================================================
class _AnimatedTotalSummaryCard extends StatefulWidget {
  final String monthKey;
  final int spent;
  final int limit;

  const _AnimatedTotalSummaryCard({
    Key? key,
    required this.monthKey,
    required this.spent,
    required this.limit,
  }) : super(key: key);

  @override
  State<_AnimatedTotalSummaryCard> createState() => _AnimatedTotalSummaryCardState();
}

class _AnimatedTotalSummaryCardState extends State<_AnimatedTotalSummaryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  int _currentSpent = 0;
  int _currentLimit = 0;
  bool _isAnimatingOut = false;

  @override
  void initState() {
    super.initState();
    _currentSpent = widget.spent;
    _currentLimit = widget.limit;

    _controller = AnimationController(
      duration: const Duration(milliseconds: 500), // Half for out, half for in
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInQuart),
    );
  }

  @override
  void didUpdateWidget(_AnimatedTotalSummaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.monthKey != widget.monthKey && !_isAnimatingOut) {
      _onMonthChanged();
    }
  }

  Future<void> _onMonthChanged() async {
    _isAnimatingOut = true;

    // Phase 1: Fade OUT old content
    await _controller.forward();

    // Phase 2: Swap data
    setState(() {
      _currentSpent = widget.spent;
      _currentLimit = widget.limit;
    });

    // Phase 3: Fade IN new content
    _controller.reverse().then((_) {
      _isAnimatingOut = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: _TotalSummaryCard(spent: _currentSpent, limit: _currentLimit),
        );
      },
    );
  }
}

class _TotalSummaryCard extends StatelessWidget {
  final int spent;
  final int limit;

  const _TotalSummaryCard({Key? key, required this.spent, required this.limit})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isOver = spent > limit;
    final ratio = limit > 0 ? spent / limit : (spent > 0 ? 2.0 : 0.0);
    final percent = (ratio * 100).round();
    final overPercent = ((ratio - 1) * 100).round();
    final remaining = limit - spent;

    final Color accent = isOver ? Colors.red : scheme.primary;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: isOver ? Colors.red.shade50 : scheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isOver ? Colors.red : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Total Pengeluaran', style: textTheme.titleSmall),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOver ? Colors.red : accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isOver ? 'OVER $overPercent%' : '$percent%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isOver ? Colors.white : accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              CurrencyFormatter.format(spent),
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: isOver ? Colors.red.shade700 : null,
              ),
            ),
            Text(
              'dari pagu ${CurrencyFormatter.format(limit)}',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0).toDouble(),
                minHeight: 10,
                color: accent,
                backgroundColor: accent.withOpacity(0.18),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isOver
                  ? 'Melebihi pagu ${CurrencyFormatter.format(-remaining)}'
                  : 'Sisa pagu ${CurrencyFormatter.format(remaining)}',
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isOver ? Colors.red.shade700 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// Sequential Animation Widget: Old fades out completely, then new fades in
// ============================================================
class _AnimatedCategoryList extends StatefulWidget {
  final String monthKey;
  final List categories;
  final ExpenseController controller;

  const _AnimatedCategoryList({
    Key? key,
    required this.monthKey,
    required this.categories,
    required this.controller,
  }) : super(key: key);

  @override
  State<_AnimatedCategoryList> createState() => _AnimatedCategoryListState();
}

class _AnimatedCategoryListState extends State<_AnimatedCategoryList>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  List _currentCategories = [];
  bool _isAnimatingOut = false;

  @override
  void initState() {
    super.initState();
    _currentCategories = widget.categories;

    _controller = AnimationController(
      duration: const Duration(milliseconds: 500), // Half for out, half for in
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInQuart),
    );
  }

  @override
  void didUpdateWidget(_AnimatedCategoryList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.monthKey != widget.monthKey && !_isAnimatingOut) {
      _onMonthChanged();
    }
  }

  Future<void> _onMonthChanged() async {
    _isAnimatingOut = true;

    // Phase 1: Fade OUT old content (from center, stay in center)
    await _controller.forward();

    // Phase 2: Swap data (this triggers rebuild with new data)
    setState(() {
      _currentCategories = widget.categories;
    });

    // Phase 3: Fade IN new content (from center, stay in center)
    _controller.reverse().then((_) {
      _isAnimatingOut = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Column(
            children: [
              for (final c in _currentCategories)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: BudgetCategoryCard(
                    category: c,
                    spent: widget.controller.spentFor(c.id),
                    onTap: () => widget.controller.editLimit(c),
                    onQuickAdd: () => widget.controller.quickAdd(c),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
