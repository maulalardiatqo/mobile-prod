import 'package:get/get.dart';

import '../controllers/entertain_controller.dart';

class EntertainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EntertainController>(
      () => EntertainController(),
    );
  }
}
