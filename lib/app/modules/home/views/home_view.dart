import 'dart:convert';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:phintraco_apps/app/routes/app_pages.dart';
import 'package:sp_util/sp_util.dart';

import '../../../widgets/menu_icon.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    // Retrieve the access JSON string from SharedPreferences
    String? accessJson = SpUtil.getString('access');

    // Initialize an empty map to hold module access
    Map<String, bool> accessMap = {};

    // Check if accessJson is not null and decode it
    if (accessJson != null) {
      try {
        // Decode the JSON string into a List of Maps (dynamic)
        List<dynamic> accessList = jsonDecode(accessJson);

        // Process each item in the decoded list
        for (var item in accessList) {
          // Ensure each item is a map and check if 'read_access' is 'T', and map it to true in the accessMap
          if (item is Map<String, dynamic> && item['read_access'] == 'T') {
            accessMap[item['modul']] = true;
          }
        }
      } catch (e) {
        // Handle any errors in case the decoding fails
        print("Error decoding access JSON: $e");
      }
    }

    return Scaffold(
        backgroundColor: Colors.white,
        body: Obx(
          () => RefreshIndicator(
            onRefresh: () async {
              controller.fetchAllData();
            },
            child: SingleChildScrollView(
              child: Container(
                width: Get.width,
                margin: const EdgeInsets.only(top: 50),
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Selamat Datang,",
                              style: TextStyle(
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              SpUtil.getString('fullname')!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          child: Image.asset(
                            "images/phintraco-new.jpg",
                            width: 50,
                          ),
                        )
                      ],
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (accessMap['attainment'] == true)
                            MenuIcon(
                              text: "Attainment",
                              action: () => Get.toNamed(Routes.ATTAINMENT),
                              counter: controller.totalNeedApproveAf.value,
                              counterConfirm: controller.totalConfirmAf.value,
                            ),
                          const SizedBox(height: 16.0),
                          if (accessMap['project_cost'] == true)
                            MenuIcon(
                              text: "Project Cost",
                              action: () => Get.toNamed(Routes.PROJECT_COST),
                              counter: controller.totalNeedApprovePc.value,
                              counterConfirm: controller.totalConfirmPc.value,
                            ),
                          const SizedBox(height: 16.0),
                          if (accessMap['budget_cost'] == true)
                            MenuIcon(
                              text: "Budget Cost",
                              action: () => Get.toNamed(Routes.BUDGET_COST),
                              counter: controller.totalNeedApproveBc.value,
                              counterConfirm: controller.totalConfirmBc.value,
                            ),
                          const SizedBox(height: 16.0),
                          if (accessMap['bill'] == true)
                            MenuIcon(
                              text: "Bill",
                              action: () => Get.toNamed(Routes.BILL),
                              counter: controller.totalNeedApprovePb.value,
                              counterConfirm: controller.totalConfirmPb.value,
                            ),
                          const SizedBox(height: 16.0),
                          if (accessMap['entertain'] == true)
                            MenuIcon(
                              text: "Claim Expense",
                              action: () => Get.toNamed(Routes.ENTERTAIN),
                              counter: controller.totalNeedApproveEn.value,
                              counterConfirm: controller.totalConfirmEn.value,
                            ),
                          const SizedBox(height: 16.0),
                          if (accessMap['purchase_order'] == true)
                            MenuIcon(
                              text: "Purchase Order (PO)",
                              action: () {},
                              counter: controller.totalNeedApprovePo.value,
                              counterConfirm: "0",
                            ),
                          const SizedBox(height: 100.0),
                          Container(
                            height: 50,
                            color: Colors.white,
                            child: OutlinedButton(
                              style: ButtonStyle(
                                shape: MaterialStateProperty.all<
                                    RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18.0),
                                    side: const BorderSide(
                                      color: Color.fromRGBO(12, 23, 79, 1),
                                    ),
                                  ),
                                ),
                              ),
                              onPressed: () => controller.logout(),
                              child: const Text(
                                'Logout',
                                style: TextStyle(
                                  color: Color.fromRGBO(12, 23, 79, 1),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
  }
}
