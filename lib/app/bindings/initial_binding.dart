import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import '../../data/repositories/finance_repository.dart';
import '../../modules/settings/controllers/settings_controller.dart';
import '../../modules/transaction_history/controllers/transaction_history_controller.dart';

/// Dependency injection untuk service & repository global.
class InitialBinding extends Bindings {
  final StorageService storage;
  final FinanceRepository repository;

  InitialBinding(this.storage, this.repository);

  @override
  void dependencies() {
    Get.put<StorageService>(storage, permanent: true);
    Get.put<FinanceRepository>(repository, permanent: true);
    Get.put<TransactionHistoryController>(TransactionHistoryController(), permanent: true);
    Get.put<SettingsController>(SettingsController(), permanent: true);
  }
}
