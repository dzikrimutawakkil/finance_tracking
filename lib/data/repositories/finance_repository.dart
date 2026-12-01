import 'package:get/get.dart';

import '../../core/constants/category_palette.dart';
import '../../core/constants/storage_keys.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/currency_formatter.dart';
import '../models/budget_category_model.dart';
import '../models/saving_pocket_model.dart';
import '../models/transaction_model.dart';

/// Akses penyimpanan lokal (Hive) + state reaktif bersama untuk semua modul.
class FinanceRepository extends GetxService {
  final StorageService _storage;

  FinanceRepository(this._storage);

  final RxList<BudgetCategoryModel> categories = <BudgetCategoryModel>[].obs;
  final RxList<SavingPocketModel> pockets = <SavingPocketModel>[].obs;
  final RxList<TransactionModel> transactions = <TransactionModel>[].obs;

  // Settings
  final RxBool hideAmounts = false.obs;

  // ---------------------------------------------------------------- init
  Future<FinanceRepository> init() async {
    await _seedIfNeeded();
    _loadAll();
    loadSettings();
    return this;
  }

  /// Public method to reload all data from storage (used after restore)
  Future<void> reloadAll() async {
    _loadAll();
  }

  /// Public method to re-seed default data if needed (used after reset)
  Future<void> reseedIfNeeded() async {
    await _seedIfNeeded();
  }

  // Settings methods
  void loadSettings() {
    hideAmounts.value = _storage.settingsBox.get(StorageKeys.hideAmountsKey, defaultValue: false) as bool;
  }

  Future<void> setHideAmounts(bool value) async {
    hideAmounts.value = value;
    await _storage.settingsBox.put(StorageKeys.hideAmountsKey, value);
  }

  static BudgetCategoryModel _seed(int order, String id, String name,
          String subtitle, String iconKey, int limit) =>
      BudgetCategoryModel(
        id: id,
        name: name,
        subtitle: subtitle,
        iconKey: iconKey,
        limit: limit,
        order: order,
        colorValue: CategoryPalette.colorValueAt(order),
      );

  static final List<BudgetCategoryModel> _defaultCategories =
      <BudgetCategoryModel>[
    _seed(0, 'cat_bensin', 'Bensin', '~Rp 100.000 / minggu', 'fuel', 430000),
    _seed(1, 'cat_sarapan', 'Sarapan', 'Pisang 8k + 2 telur', 'breakfast',
        265000),
    _seed(2, 'cat_makan_siang', 'Makan Siang',
        'Jumat & weekend (Senin–Kamis ditanggung kantor)', 'lunch', 250000),
    _seed(3, 'cat_makan_malam', 'Makan Malam & Kopi/Air', '', 'dinner',
        450000),
    _seed(4, 'cat_kucing', 'Pakan & Kebutuhan Kucing', '~Rp 50.000 / minggu',
        'cat', 215000),
    _seed(5, 'cat_kuota', 'Kuota & Kebersihan Diri', '', 'data', 190000),
    _seed(6, 'cat_servis', 'Oli, Servis Motor & Darurat', '', 'service',
        200000),
  ];

  Future<void> _seedIfNeeded() async {
    final seeded = _storage.settingsBox
        .get(StorageKeys.seededKey, defaultValue: false) as bool;
    if (seeded) return;

    for (final c in _defaultCategories) {
      await _storage.categoriesBox.put(c.id, c.toMap());
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final defaultPockets = <SavingPocketModel>[
      SavingPocketModel(
        id: 'pocket_nikah',
        name: 'Tabungan Nikah (Porsi Mandiri)',
        target: 48000000,
        createdAt: now,
        colorValue: 0xFF8E24AA, // ungu
        iconKey: 'gift',
      ),
      SavingPocketModel(
        id: 'pocket_rumah',
        name: 'Buyback Rumah (2027–2028)',
        target: 51905000,
        createdAt: now + 1,
        colorValue: 0xFF43A047, // hijau
        iconKey: 'home',
      ),
    ];
    for (final p in defaultPockets) {
      await _storage.pocketsBox.put(p.id, p.toMap());
    }

    await _storage.settingsBox.put(StorageKeys.seededKey, true);
  }

  void _loadAll() {
    final cats = _storage.categoriesBox.values
        .map((e) =>
            BudgetCategoryModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    categories.assignAll(cats);

    final pks = _storage.pocketsBox.values
        .map((e) =>
            SavingPocketModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    pockets.assignAll(pks);

    final txs = _storage.transactionsBox.values
        .map((e) =>
            TransactionModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    transactions.assignAll(txs);
  }

  // ----------------------------------------------------------- queries
  int spentForCategory(String categoryId, String monthKey) {
    var total = 0;
    for (final t in transactions) {
      if (t.type == TransactionType.expense &&
          t.targetId == categoryId &&
          CurrencyFormatter.monthKey(t.date) == monthKey) {
        total += t.amount;
      }
    }
    return total;
  }

  int totalByType(String type) {
    var total = 0;
    for (final t in transactions) {
      if (t.type == type) total += t.amount;
    }
    return total;
  }

  // -------------------------------------------------------- categories
  Future<void> updateCategoryLimit(String id, int limit) async {
    final index = categories.indexWhere((c) => c.id == id);
    if (index < 0) return;
    final updated = categories[index].copyWith(limit: limit);
    await _storage.categoriesBox.put(id, updated.toMap());
    categories[index] = updated;
  }

  Future<void> addCategory({
    required String name,
    required int limit,
    required String iconKey,
    required int colorValue,
    String subtitle = '',
  }) async {
    var maxOrder = -1;
    for (final c in categories) {
      if (c.order > maxOrder) maxOrder = c.order;
    }
    final category = BudgetCategoryModel(
      id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      subtitle: subtitle,
      iconKey: iconKey,
      limit: limit,
      colorValue: colorValue,
      order: maxOrder + 1,
    );
    await _storage.categoriesBox.put(category.id, category.toMap());
    categories.add(category);
  }

  Future<void> updateCategory(BudgetCategoryModel updated) async {
    final index = categories.indexWhere((c) => c.id == updated.id);
    if (index < 0) return;
    await _storage.categoriesBox.put(updated.id, updated.toMap());
    categories[index] = updated;
  }

  /// Hapus pos. Catatan pengeluaran lama tetap tersimpan (uang memang sudah
  /// keluar), tetapi tidak lagi dihitung di pos mana pun.
  Future<void> deleteCategory(String id) async {
    await _storage.categoriesBox.delete(id);
    categories.removeWhere((c) => c.id == id);
  }

  /// Dipanggil langsung dari onReorder milik ReorderableListView.
  Future<void> reorderCategories(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final list = categories.toList();
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    final reordered = <BudgetCategoryModel>[
      for (var i = 0; i < list.length; i++) list[i].copyWith(order: i),
    ];
    categories.assignAll(reordered);
    await _storage.categoriesBox.putAll(<String, dynamic>{
      for (final c in reordered) c.id: c.toMap(),
    });
  }

  // ----------------------------------------------------------- pockets
  Future<void> addPocket(String name, int target, int colorValue, String iconKey) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final pocket = SavingPocketModel(
      id: 'pocket_$now',
      name: name,
      target: target,
      createdAt: now,
      colorValue: colorValue,
      iconKey: iconKey,
    );
    await _storage.pocketsBox.put(pocket.id, pocket.toMap());
    pockets.add(pocket);
  }

  Future<void> updatePocketTarget(String id, int target) async {
    final index = pockets.indexWhere((p) => p.id == id);
    if (index < 0) return;
    final updated = pockets[index].copyWith(target: target);
    await _storage.pocketsBox.put(id, updated.toMap());
    pockets[index] = updated;
  }

  Future<void> updatePocket(SavingPocketModel updated) async {
    final index = pockets.indexWhere((p) => p.id == updated.id);
    if (index < 0) return;
    await _storage.pocketsBox.put(updated.id, updated.toMap());
    pockets[index] = updated;
  }

  /// Hapus kantong beserta transaksi spare-nya (saldo kembali ke sisa kas).
  Future<void> deletePocket(String id) async {
    await _storage.pocketsBox.delete(id);
    pockets.removeWhere((p) => p.id == id);

    final related = transactions
        .where((t) => t.type == TransactionType.saving && t.targetId == id)
        .map((t) => t.id)
        .toList();
    if (related.isNotEmpty) {
      await _storage.transactionsBox.deleteAll(related);
      transactions.removeWhere((t) => related.contains(t.id));
    }
  }

  Future<void> reorderPockets(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final list = pockets.toList();
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    pockets.assignAll(list);
    await _storage.pocketsBox.putAll(<String, dynamic>{
      for (final p in list) p.id: p.toMap(),
    });
  }

  // ------------------------------------------------------ transactions
  Future<void> addTransaction(TransactionModel tx) async {
    await _storage.transactionsBox.put(tx.id, tx.toMap());
    transactions.add(tx);
    transactions.sort((a, b) => b.date.compareTo(a.date));

    if (tx.type == TransactionType.saving) {
      final index = pockets.indexWhere((p) => p.id == tx.targetId);
      if (index >= 0) {
        final updated =
            pockets[index].copyWith(balance: pockets[index].balance + tx.amount);
        await _storage.pocketsBox.put(updated.id, updated.toMap());
        pockets[index] = updated;
      }
    }
  }

  /// Hapus transaksi (dipakai untuk "Batalkan"). Saldo kantong ikut dikoreksi.
  Future<void> deleteTransaction(String id) async {
    final index = transactions.indexWhere((t) => t.id == id);
    if (index < 0) return;
    final tx = transactions[index];
    await _storage.transactionsBox.delete(id);
    transactions.removeAt(index);

    if (tx.type == TransactionType.saving) {
      final pIndex = pockets.indexWhere((p) => p.id == tx.targetId);
      if (pIndex >= 0) {
        final updated = pockets[pIndex]
            .copyWith(balance: pockets[pIndex].balance - tx.amount);
        await _storage.pocketsBox.put(updated.id, updated.toMap());
        pockets[pIndex] = updated;
      }
    }
  }

  /// Update transaksi yang sudah ada. Saldo kantong dikoreksi selisihnya.
  Future<void> updateTransaction(TransactionModel updatedTx) async {
    final index = transactions.indexWhere((t) => t.id == updatedTx.id);
    if (index < 0) return;
    final oldTx = transactions[index];

    // Jika tipe saving, koreksi saldo kantong berdasarkan selisih amount
    if (oldTx.type == TransactionType.saving && updatedTx.type == TransactionType.saving) {
      final pIndex = pockets.indexWhere((p) => p.id == updatedTx.targetId);
      if (pIndex >= 0) {
        final diff = updatedTx.amount - oldTx.amount;
        final updated = pockets[pIndex]
            .copyWith(balance: pockets[pIndex].balance + diff);
        await _storage.pocketsBox.put(updated.id, updated.toMap());
        pockets[pIndex] = updated;
      }
    } else if (oldTx.type == TransactionType.saving && updatedTx.type != TransactionType.saving) {
      // Dari saving ke non-saving: kurangi saldo kantong lama
      final pIndex = pockets.indexWhere((p) => p.id == oldTx.targetId);
      if (pIndex >= 0) {
        final updated = pockets[pIndex]
            .copyWith(balance: pockets[pIndex].balance - oldTx.amount);
        await _storage.pocketsBox.put(updated.id, updated.toMap());
        pockets[pIndex] = updated;
      }
    } else if (oldTx.type != TransactionType.saving && updatedTx.type == TransactionType.saving) {
      // Dari non-saving ke saving: tambah saldo kantong baru
      final pIndex = pockets.indexWhere((p) => p.id == updatedTx.targetId);
      if (pIndex >= 0) {
        final updated = pockets[pIndex]
            .copyWith(balance: pockets[pIndex].balance + updatedTx.amount);
        await _storage.pocketsBox.put(updated.id, updated.toMap());
        pockets[pIndex] = updated;
      }
    }

    await _storage.transactionsBox.put(updatedTx.id, updatedTx.toMap());
    transactions[index] = updatedTx;
    transactions.sort((a, b) => b.date.compareTo(a.date));
  }
}
