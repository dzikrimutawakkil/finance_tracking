import 'package:get/get.dart';

import '../../expense/controllers/expense_controller.dart';
import '../../savings/controllers/savings_controller.dart';
import '../../transaction_input/controllers/transaction_input_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<ExpenseController>(() => ExpenseController());
    Get.lazyPut<SavingsController>(() => SavingsController());
    Get.lazyPut<TransactionInputController>(
        () => TransactionInputController());
  }
}
