import 'package:get/get.dart';

import '../controllers/budget_cost_controller.dart';

class BudgetCostBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BudgetCostController>(
      () => BudgetCostController(),
    );
  }
}
