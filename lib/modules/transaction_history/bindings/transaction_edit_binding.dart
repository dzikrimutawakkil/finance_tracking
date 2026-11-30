import 'package:get/get.dart';

import '../controllers/transaction_edit_controller.dart';

class TransactionEditBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TransactionEditController>(() => TransactionEditController());
  }
}