import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart' show CurrencyFormatter;
import '../controllers/expense_controller.dart'
    show ExpenseController;
import 'widgets/budget_category_card.dart';

class ExpenseView extends GetView<ExpenseController> {
  const ExpenseView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Obx(() {
        final categories = controller.categories;
        final monthLabel = controller.monthLabel;
        final totalSpent = controller.totalSpent;
        final totalLimit = controller.totalLimit;
        final monthKey = controller.monthKey;

        return CustomScrollView(
          slivers: [
            // Sticky header with gradient background
            SliverPersistentHeader(
              pinned: true,
              delegate: _ExpenseHeaderDelegate(
                monthLabel: monthLabel,
                onPrevious: controller.previousMonth,
                onNext: controller.nextMonth,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.surface,
                        context.surfaceContainerLowest,
                      ],
                    ),
                    border: Border(
                      bottom: BorderSide(
                        color: context.outlineVariant.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Left: Avatar
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Center(
                                  child: _GradientAvatar(
                                    icon: Icons.receipt_long_rounded,
                                    gradient: LinearGradient(
                                      colors: [Color(0xFF00796B), Color(0xFF009688)],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Pengeluaran Bulanan',
                                      style: textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      monthLabel,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Right: Nav Buttons
                          Positioned(
                            right: 0,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _MonthNavButton(
                                    icon: Icons.chevron_left_rounded,
                                    onTap: controller.previousMonth,
                                    tooltip: 'Bulan sebelumnya',
                                  ),
                                  const SizedBox(width: 6),
                                  _MonthNavButton(
                                    icon: Icons.chevron_right_rounded,
                                    onTap: controller.nextMonth,
                                    tooltip: 'Bulan berikutnya',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ============ TOTAL SUMMARY CARD (Original Design + Hide Toggle) ============
                    Obx(() => _AnimatedTotalSummaryCard(
                          monthKey: monthKey,
                          spent: totalSpent,
                          limit: totalLimit,
                          hideAmounts: controller.hideAmounts,
                          onToggleHide: controller.toggleHideAmounts,
                        )),

                    const SizedBox(height: 24),

                    // ============ SECTION HEADER WITH COUNT BADGE & TEXT BUTTON ============
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const _SectionTitle('Pos Pengeluaran'),
                        if (categories.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          _CountBadge(count: categories.length),
                        ],
                        const Spacer(),
                        TextButton.icon(
                          onPressed: controller.openManage,
                          icon: const Icon(Icons.tune_rounded, size: 16),
                          label: const Text('Kelola'),
                          style: TextButton.styleFrom(
                            foregroundColor: colorScheme.primary,
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),
                    Text(
                      'Ketuk kartu untuk ubah limit. Tombol + untuk input cepat.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ============ CATEGORY LIST (Original Padding) ============
                    _AnimatedCategoryList(
                      monthKey: monthKey,
                      categories: categories,
                      controller: controller,
                    ),

                    const SizedBox(height: 12), // Bottom nav padding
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

// ============================================================
// CUSTOM SLIVER HEADER DELEGATE
// ============================================================
class _ExpenseHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String monthLabel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final Widget child;

  _ExpenseHeaderDelegate({
    required this.monthLabel,
    required this.onPrevious,
    required this.onNext,
    required this.child,
  });

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => 110;

  @override
  double get minExtent => 110;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return oldDelegate is _ExpenseHeaderDelegate &&
        oldDelegate.monthLabel != monthLabel;
  }
}

// ============================================================
// GRADIENT AVATAR
// ============================================================
class _GradientAvatar extends StatelessWidget {
  final IconData icon;
  final Gradient gradient;
  static const double _size = 44;

  const _GradientAvatar({
    Key? key,
    required this.icon,
    required this.gradient,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: _size * 0.5),
    );
  }
}

// ============================================================
// MONTH NAVIGATION BUTTON
// ============================================================
class _MonthNavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _MonthNavButton({
    Key? key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.outlineVariant.withOpacity(0.3),
              ),
            ),
            child: Icon(icon, color: colorScheme.onSurface, size: 22),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SECTION TITLE
// ============================================================
class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Text(
      text,
      style: textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
    );
  }
}

// ============================================================
// COUNT BADGE (Red Pill)
// ============================================================
class _CountBadge extends StatelessWidget {
  final int count;

  const _CountBadge({Key? key, required this.count}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: context.expenseColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          height: 1,
        ),
      ),
    );
  }
}

// ============================================================
// ANIMATED TOTAL SUMMARY CARD (Fade + Scale on Month Change)
// ============================================================
class _AnimatedTotalSummaryCard extends StatefulWidget {
  final String monthKey;
  final int spent;
  final int limit;
  final bool hideAmounts;
  final VoidCallback onToggleHide;

  const _AnimatedTotalSummaryCard({
    Key? key,
    required this.monthKey,
    required this.spent,
    required this.limit,
    required this.hideAmounts,
    required this.onToggleHide,
  }) : super(key: key);

  @override
  State<_AnimatedTotalSummaryCard> createState() =>
      _AnimatedTotalSummaryCardState();
}

class _AnimatedTotalSummaryCardState extends State<_AnimatedTotalSummaryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  int _currentSpent = 0;
  int _currentLimit = 0;
  bool _isAnimatingOut = false;

  @override
  void initState() {
    super.initState();
    _currentSpent = widget.spent;
    _currentLimit = widget.limit;

    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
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
    await _controller.forward();
    setState(() {
      _currentSpent = widget.spent;
      _currentLimit = widget.limit;
    });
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
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: _TotalSummaryCard(
              spent: _currentSpent,
              limit: _currentLimit,
              hideAmounts: widget.hideAmounts,
              onToggleHide: widget.onToggleHide,
            ),
          ),
        );
      },
    );
  }
}

class _TotalSummaryCard extends StatelessWidget {
  final int spent;
  final int limit;
  final bool hideAmounts;
  final VoidCallback onToggleHide;

  const _TotalSummaryCard({
    Key? key,
    required this.spent,
    required this.limit,
    required this.hideAmounts,
    required this.onToggleHide,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final isOver = spent > limit;
    final ratio = limit > 0 ? spent / limit : (spent > 0 ? 2.0 : 0.0);
    final percent = (ratio * 100).round();
    final overPercent = ((ratio - 1) * 100).round();
    final remaining = limit - spent;

    final Color accent = isOver ? context.expenseColor : Theme.of(context).primaryColor;
    final Color cardColor = isOver ? context.expenseContainer : context.primaryContainer;
    final Color borderColor = isOver ? context.expenseColor : Colors.transparent;
    final Color textColor = isOver ? context.expenseColor : context.incomeColor;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: borderColor,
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
                const SizedBox(width: 8),
                // Hide/Show Toggle Button (INSIDE CARD)
                _HideToggleButton(
                  hideAmounts: hideAmounts,
                  onToggle: onToggleHide,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              CurrencyFormatter.format(spent, hide: hideAmounts),
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: isOver ? context.expenseColor : null,
              ),
            ),
            Text(
              'dari pagu ${CurrencyFormatter.format(limit, hide: hideAmounts)}',
              style: textTheme.bodyMedium?.copyWith(color: context.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio.clamp(0.0, 1.0).toDouble(),
                      minHeight: 10,
                      color: accent,
                      backgroundColor: accent.withOpacity(0.18),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  isOver ? 'OVER $overPercent%' : '$percent%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isOver ? context.onExpense : accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  isOver ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                  size: 16,
                  color: textColor,
                ),
                const SizedBox(width: 8),
                Text(
                  isOver
                      ? 'Melebihi pagu ${CurrencyFormatter.format(-remaining, hide: hideAmounts)}'
                      : 'Sisa pagu ${CurrencyFormatter.format(remaining, hide: hideAmounts)}',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// HIDE TOGGLE BUTTON (Inside Card)
// ============================================================
class _HideToggleButton extends StatefulWidget {
  final bool hideAmounts;
  final VoidCallback onToggle;

  const _HideToggleButton({
    Key? key,
    required this.hideAmounts,
    required this.onToggle,
  }) : super(key: key);

  @override
  State<_HideToggleButton> createState() => _HideToggleButtonState();
}

class _HideToggleButtonState extends State<_HideToggleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.hideAmounts) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_HideToggleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hideAmounts != widget.hideAmounts) {
      widget.hideAmounts ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onToggle,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedBuilder(
          animation: _rotationAnimation,
          builder: (context, child) {
            return Transform.rotate(
              angle: _rotationAnimation.value * 3.14159,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: context.outlineVariant.withOpacity(0.3),
                  ),
                ),
                child: Icon(
                  widget.hideAmounts
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ============================================================
// ANIMATED CATEGORY LIST (Sequential Fade on Month Change)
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
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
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
              if (_currentCategories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 64,
                          color: context.onSurfaceVariant.withOpacity(0.4),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Belum ada pos pengeluaran',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: context.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tambahkan pos baru di menu Kelola',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: context.onSurfaceVariant.withOpacity(0.7),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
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