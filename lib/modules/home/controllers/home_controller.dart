import 'package:get/get.dart';

import '../../../data/repositories/finance_repository.dart';

class HomeController extends GetxController {
  final RxInt currentIndex = 0.obs;
  final FinanceRepository _repo = Get.find<FinanceRepository>();

  void changeTab(int index) => currentIndex.value = index;

  // Settings
  bool get hideAmounts => _repo.hideAmounts.value;
  void toggleHideAmounts() => _repo.setHideAmounts(!_repo.hideAmounts.value);
}
