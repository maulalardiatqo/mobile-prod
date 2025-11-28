import 'package:get/get.dart';

import '../controllers/attainment_controller.dart';

class AttainmentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AttainmentController>(
      () => AttainmentController(),
    );
  }
}
