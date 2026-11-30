import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/storage_keys.dart';

/// Inisialisasi & manajemen Hive Box.
/// Data disimpan sebagai Map (tanpa code generation / TypeAdapter).
class StorageService extends GetxService {
  late final Box<dynamic> categoriesBox;
  late final Box<dynamic> pocketsBox;
  late final Box<dynamic> transactionsBox;
  late final Box<dynamic> settingsBox;

  Future<StorageService> init() async {
    await Hive.initFlutter();
    categoriesBox = await Hive.openBox<dynamic>(StorageKeys.categoriesBox);
    pocketsBox = await Hive.openBox<dynamic>(StorageKeys.pocketsBox);
    transactionsBox = await Hive.openBox<dynamic>(StorageKeys.transactionsBox);
    settingsBox = await Hive.openBox<dynamic>(StorageKeys.settingsBox);
    return this;
  }
}
