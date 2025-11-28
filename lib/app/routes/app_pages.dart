import 'package:get/get.dart';

import '../modules/attainment/bindings/attainment_binding.dart';
import '../modules/attainment/views/attainment_view.dart';
import '../modules/bill/bindings/bill_binding.dart';
import '../modules/bill/views/bill_view.dart';
import '../modules/budget_cost/bindings/budget_cost_binding.dart';
import '../modules/budget_cost/views/budget_cost_view.dart';
import '../modules/entertain/bindings/entertain_binding.dart';
import '../modules/entertain/views/entertain_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/project_cost/bindings/project_cost_binding.dart';
import '../modules/project_cost/views/project_cost_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.LOGIN;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.ATTAINMENT,
      page: () => const AttainmentView(),
      binding: AttainmentBinding(),
    ),
    GetPage(
      name: _Paths.PROJECT_COST,
      page: () => const ProjectCostView(),
      binding: ProjectCostBinding(),
    ),
    GetPage(
      name: _Paths.BUDGET_COST,
      page: () => const BudgetCostView(),
      binding: BudgetCostBinding(),
    ),
    GetPage(
      name: _Paths.BILL,
      page: () => const BillView(),
      binding: BillBinding(),
    ),
    GetPage(
      name: _Paths.ENTERTAIN,
      page: () => const EntertainView(),
      binding: EntertainBinding(),
    ),
  ];
}
