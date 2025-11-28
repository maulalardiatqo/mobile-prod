import 'dart:async';

import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:phintraco_apps/app/modules/project_cost/controllers/project_cost_controller.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/confirm/list_confirmation_view.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/filter_view.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/project_cost_detail_view.dart';
import 'package:phintraco_apps/app/routes/app_pages.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

Timer? _debounceTimer;
void debounce(void Function() callback, Duration duration) {
  if (_debounceTimer != null) {
    _debounceTimer!.cancel();
  }
  _debounceTimer = Timer(duration, callback);
}

class ProjectCostView extends GetView<ProjectCostController> {
  const ProjectCostView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final ProjectCostController controller = Get.find<ProjectCostController>();
    final RefreshController refreshController =
        RefreshController(initialRefresh: false);
    return WillPopScope(
      onWillPop: () async {
        Get.offAllNamed(Routes.HOME);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('List Project Cost'),
          backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
          foregroundColor: Colors.white,
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () {
                Get.to(() => const FilterView());
              },
            ),
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.list),
                  onPressed: () {
                    Get.to(() => const ListConfirmationView());
                  },
                ),
                Obx(() => controller.totalConfirmPc.value == '0'
                    ? const SizedBox.shrink()
                    : Positioned(
                        right: 4,
                        top: 4,
                        child: Container(
                          padding: const EdgeInsets.all(4.0),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            controller.totalConfirmPc.value,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.0,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: controller.searchController,
                decoration: InputDecoration(
                  hintText: 'Search...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
                onChanged: (value) {
                  debounce(() {
                    controller.page = 1;
                    controller.getData(); // Refresh data after a delay
                  }, const Duration(milliseconds: 500));
                },
              ),
            ),
            Expanded(
              child: Obx(
                () => controller.listData.isEmpty
                    ? const Center(
                        child: Text("No data to approve"),
                      )
                    : SmartRefresher(
                        controller: refreshController,
                        onRefresh: () async {
                          controller.page = 1;
                          controller.getData();
                          refreshController.refreshCompleted();
                        },
                        onLoading: () async {
                          controller.page++;
                          controller.getMoreData();
                          refreshController.loadComplete();
                        },
                        enablePullUp: true,
                        child: ListView.separated(
                          itemCount: controller.listData.length,
                          itemBuilder: (BuildContext context, int index) {
                            var item = controller.listData[index];
                            String revisionTrans = item['pc_revision'] ?? '-';
                            bool isOnConfirmation =
                                item['on_confirmation'] == 'T';
                            return ListTile(
                              title: Row(
                                children: [
                                  if (isOnConfirmation)
                                    Container(
                                      margin: const EdgeInsets.only(
                                          right:
                                              8), // Add some space after the icon
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.orange,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons
                                            .help_outline, // Use a question mark icon
                                        color: Colors.white,
                                        size: 16, // Adjust the size of the icon
                                      ),
                                    ),
                                  Expanded(
                                      child: Text(item['pc_no_project_cost'])),
                                ],
                              ),
                              subtitle: Text(
                                  "Proyek : ${item['pc_nama_proyek']} | Revision : $revisionTrans"),
                              trailing: const Icon(Icons.arrow_forward_ios),
                              onTap: () {
                                Get.to(
                                    () => ProjectCostDetailPage(
                                        transID: item['project_cost_id']),
                                    transition: Transition.rightToLeft);
                              },
                            );
                          },
                          separatorBuilder: (BuildContext context, int index) {
                            return const Divider();
                          },
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
