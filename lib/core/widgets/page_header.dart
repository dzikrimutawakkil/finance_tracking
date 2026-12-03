import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../modules/expense/controllers/expense_controller.dart';
import '../../modules/savings/controllers/savings_controller.dart';
import '../../modules/transaction_history/controllers/transaction_history_controller.dart';
import '../../modules/home/controllers/home_controller.dart';

/// Unified page header widget that can be used as a Sliver in CustomScrollView
/// This replaces individual AppBars for a seamless, integrated look
class PageHeader extends StatelessWidget {
  final int currentTab;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onManageTap;
  final VoidCallback? onFilterTap;
  final VoidCallback? onClearFiltersTap;
  final VoidCallback? onHideAmountsTap;
  final bool? hideAmounts;
  final String? title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool showBackButton;

  const PageHeader({
    Key? key,
    required this.currentTab,
    this.onSettingsTap,
    this.onManageTap,
    this.onFilterTap,
    this.onClearFiltersTap,
    this.onHideAmountsTap,
    this.hideAmounts,
    this.title,
    this.actions,
    this.bottom,
    this.showBackButton = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    return SliverToBoxAdapter(
      child: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar with title and actions
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    if (showBackButton)
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Get.back(),
                        tooltip: 'Kembali',
                      )
                    else
                      const SizedBox(width: 48), // Balance the space
                    Expanded(
                      child: Text(
                        title ?? _getDefaultTitle(currentTab),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                        textAlign: showBackButton ? TextAlign.left : TextAlign.center,
                      ),
                    ),
                    if (actions != null)
                      Row(mainAxisSize: MainAxisSize.min, children: actions!)
                    else
                      Row(mainAxisSize: MainAxisSize.min, children: _buildDefaultActions(context, homeController)),
                  ],
                ),
              ),
              // Optional bottom section (like filter chips, search bar, etc.)
              if (bottom != null) bottom!,
            ],
          ),
        ),
      ),
    );
  }

  String _getDefaultTitle(int tab) {
    switch (tab) {
      case 0:
        return 'Pengeluaran Bulanan';
      case 1:
        return 'Tabungan / Spare';
      case 2:
        return 'Input Transaksi';
      case 3:
        return 'Riwayat Transaksi';
      case 4:
        return 'Pengaturan';
      default:
        return 'Dompet Rencana';
    }
  }

  List<Widget> _buildDefaultActions(BuildContext context, HomeController homeController) {
    switch (currentTab) {
      case 0: // Expense
        final expenseController = Get.find<ExpenseController>();
        return [
          Obx(() => IconButton(
                tooltip: expenseController.hideAmounts ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                icon: Icon(expenseController.hideAmounts ? Icons.visibility_off : Icons.visibility),
                onPressed: expenseController.toggleHideAmounts,
              )),
          IconButton(
            tooltip: 'Kelola pos',
            icon: const Icon(Icons.tune),
            onPressed: expenseController.openManage,
          ),
        ];

      case 1: // Savings
        final savingsController = Get.find<SavingsController>();
        return [
          Obx(() => IconButton(
                tooltip: savingsController.hideAmounts ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                icon: Icon(savingsController.hideAmounts ? Icons.visibility_off : Icons.visibility),
                onPressed: savingsController.toggleHideAmounts,
              )),
          IconButton(
            tooltip: 'Kelola kantong',
            icon: const Icon(Icons.tune),
            onPressed: savingsController.openManage,
          ),
        ];

      case 3: // Transaction History
        final historyController = Get.find<TransactionHistoryController>();
        return [
          Obx(() => IconButton(
                tooltip: historyController.hideAmounts ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                icon: Icon(historyController.hideAmounts ? Icons.visibility_off : Icons.visibility),
                onPressed: historyController.toggleHideAmounts,
              )),
          IconButton(
            tooltip: 'Filter',
            icon: const Icon(Icons.filter_list),
            onPressed: onFilterTap,
          ),
          Obx(() {
            if (historyController.searchQuery.value.isNotEmpty ||
                historyController.selectedType.value != 'all' ||
                historyController.startDate.value != null ||
                historyController.endDate.value != null) {
              return IconButton(
                tooltip: 'Hapus Filter',
                icon: const Icon(Icons.clear_all),
                onPressed: historyController.clearFilters,
              );
            }
            return const SizedBox.shrink();
          }),
        ];

      case 4: // Settings - no actions needed
        return [const SizedBox(width: 48)];

      default:
        return [const SizedBox(width: 48)];
    }
  }
}

/// Sliver version of the header for use in CustomScrollView
class SliverPageHeader extends StatelessWidget {
  final int currentTab;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onManageTap;
  final VoidCallback? onFilterTap;
  final VoidCallback? onClearFiltersTap;
  final VoidCallback? onHideAmountsTap;
  final bool? hideAmounts;
  final String? title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool showBackButton;
  final double? expandedHeight;
  final bool pinned;

  const SliverPageHeader({
    Key? key,
    required this.currentTab,
    this.onSettingsTap,
    this.onManageTap,
    this.onFilterTap,
    this.onClearFiltersTap,
    this.onHideAmountsTap,
    this.hideAmounts,
    this.title,
    this.actions,
    this.bottom,
    this.showBackButton = false,
    this.expandedHeight,
    this.pinned = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    if (expandedHeight != null) {
      return SliverAppBar(
        expandedHeight: expandedHeight,
        pinned: pinned,
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        flexibleSpace: FlexibleSpaceBar(
          titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
          centerTitle: !showBackButton,
          title: Text(
            title ?? _getDefaultTitle(currentTab),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        actions: actions ?? _buildDefaultActions(context, homeController),
        bottom: bottom != null ? PreferredSize(preferredSize: Size.fromHeight(bottom!.preferredSize.height), child: bottom!) : null,
      );
    }

    return SliverToBoxAdapter(
      child: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    if (showBackButton)
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Get.back(),
                        tooltip: 'Kembali',
                      )
                    else
                      const SizedBox(width: 48),
                    Expanded(
                      child: Text(
                        title ?? _getDefaultTitle(currentTab),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                        textAlign: showBackButton ? TextAlign.left : TextAlign.center,
                      ),
                    ),
                    if (actions != null)
                      Row(mainAxisSize: MainAxisSize.min, children: actions!)
                    else
                      Row(mainAxisSize: MainAxisSize.min, children: _buildDefaultActions(context, homeController)),
                  ],
                ),
              ),
              if (bottom != null) bottom!,
            ],
          ),
        ),
      ),
    );
  }

  String _getDefaultTitle(int tab) {
    switch (tab) {
      case 0:
        return 'Pengeluaran Bulanan';
      case 1:
        return 'Tabungan / Spare';
      case 2:
        return 'Input Transaksi';
      case 3:
        return 'Riwayat Transaksi';
      case 4:
        return 'Pengaturan';
      default:
        return 'Dompet Rencana';
    }
  }

  List<Widget> _buildDefaultActions(BuildContext context, HomeController homeController) {
    switch (currentTab) {
      case 0:
        final expenseController = Get.find<ExpenseController>();
        return [
          Obx(() => IconButton(
                tooltip: expenseController.hideAmounts ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                icon: Icon(expenseController.hideAmounts ? Icons.visibility_off : Icons.visibility),
                onPressed: expenseController.toggleHideAmounts,
              )),
          IconButton(
            tooltip: 'Kelola pos',
            icon: const Icon(Icons.tune),
            onPressed: expenseController.openManage,
          ),
        ];

      case 1:
        final savingsController = Get.find<SavingsController>();
        return [
          Obx(() => IconButton(
                tooltip: savingsController.hideAmounts ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                icon: Icon(savingsController.hideAmounts ? Icons.visibility_off : Icons.visibility),
                onPressed: savingsController.toggleHideAmounts,
              )),
          IconButton(
            tooltip: 'Kelola kantong',
            icon: const Icon(Icons.tune),
            onPressed: savingsController.openManage,
          ),
        ];

      case 3:
        final historyController = Get.find<TransactionHistoryController>();
        return [
          Obx(() => IconButton(
                tooltip: historyController.hideAmounts ? 'Tampilkan nominal' : 'Sembunyikan nominal',
                icon: Icon(historyController.hideAmounts ? Icons.visibility_off : Icons.visibility),
                onPressed: historyController.toggleHideAmounts,
              )),
          IconButton(
            tooltip: 'Filter',
            icon: const Icon(Icons.filter_list),
            onPressed: onFilterTap,
          ),
          Obx(() {
            if (historyController.searchQuery.value.isNotEmpty ||
                historyController.selectedType.value != 'all' ||
                historyController.startDate.value != null ||
                historyController.endDate.value != null) {
              return IconButton(
                tooltip: 'Hapus Filter',
                icon: const Icon(Icons.clear_all),
                onPressed: historyController.clearFilters,
              );
            }
            return const SizedBox.shrink();
          }),
        ];

      case 4:
        return [const SizedBox(width: 48)];

      default:
        return [const SizedBox(width: 48)];
    }
  }
}