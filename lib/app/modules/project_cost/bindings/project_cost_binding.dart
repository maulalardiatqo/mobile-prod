import 'package:get/get.dart';

import '../controllers/project_cost_controller.dart';

class ProjectCostBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProjectCostController>(
      () => ProjectCostController(),
    );
  }
}
