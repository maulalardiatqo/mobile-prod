import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/confirm/confirmation_process_view.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/confirm/new_confirmation_view.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/project_cost_detail_previous_view.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/project_cost_pdf_view.dart';
import 'package:phintraco_apps/app/routes/app_pages.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../attainment/controllers/attainment_pdf_api.dart';
import '../controllers/project_cost_controller.dart';
import 'project_cost_system_notes_view.dart';

class ProjectCostDetailPage extends StatefulWidget {
  final String transID;

  const ProjectCostDetailPage({super.key, required this.transID});

  @override
  _ProjectCostDetailPageState createState() => _ProjectCostDetailPageState();
}

class _ProjectCostDetailPageState extends State<ProjectCostDetailPage> {
  late String transID;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    transID = widget.transID;
    final shouldRefresh =
        ModalRoute.of(context)?.settings.arguments as bool? ?? false;

    if (shouldRefresh) {
      Get.find<ProjectCostController>().getSingleData(transID);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Register the controller with Get
    Get.put<ProjectCostController>(ProjectCostController());
    Get.find<ProjectCostController>().getSingleData(transID);
    initializeDateFormatting("id_ID", null);
    final formatCurrency = NumberFormat.currency(
        symbol: 'IDR ', decimalDigits: 0, locale: 'id_ID');
    final formatDateTime = DateFormat('dd MMMM yyyy', 'id_ID');
    final RefreshController refreshController =
        RefreshController(initialRefresh: false);
    return WillPopScope(
      onWillPop: () async {
        Get.toNamed(Routes.PROJECT_COST);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detail'),
          elevation: 0,
          backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
          foregroundColor: Colors.white,
        ),
        body: SmartRefresher(
          controller: refreshController,
          onRefresh: () async {
            Get.find<ProjectCostController>().getSingleData(transID);
            refreshController.refreshCompleted();
          },
          child: Obx(() {
            if (Get.find<ProjectCostController>().transData.value.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            } else {
              final data = Get.find<ProjectCostController>().transData.value;
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16.0),
                      children: [
                        _buildDataRow('PROJECT COST NO',
                            data['pc_no_project_cost'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                            'PROJECT COST DATE', data['pc_date'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                            'CUSTOMER NAME', data['customer_name'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                            'SUBSIDIARY', data['subsidiary_name'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                            'NAMA PROYEK', data['pc_nama_proyek'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                            'JENIS PROYEK', data['pc_jenis_proyek'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('REVISION', data['pc_revision'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        if (data['pc_revision'] != null)
                          _buildDataRowLink(
                            'PREVIOUS PROJECT COST',
                            'Click to view',
                            data['old_pc'] ?? '-',
                          ),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                          'MULAI PROYEK',
                          data['pc_mulai_proyek'] ?? '-',
                        ),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('AKHIR PERIODE PROYEK',
                            data['pc_akhir_periode_proyek'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('NOMOR PKS', data['pc_nomor_pks'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('NOTES', data['pc_note'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('PERIOD', data['period_name'] ?? '-'),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 45,
                    margin: const EdgeInsets.all(10),
                    child: OutlinedButton(
                      onPressed: () {
                        _showActionBottomSheet(context, transID,
                            data); // Pass the attainmentId here
                      },
                      style: ButtonStyle(
                        side: MaterialStateProperty.all<BorderSide>(
                          const BorderSide(
                              color: Color.fromRGBO(12, 23, 79, 1)),
                        ),
                        foregroundColor:
                            MaterialStateProperty.resolveWith<Color>(
                          (Set<MaterialState> states) {
                            if (states.contains(MaterialState.pressed)) {
                              return const Color.fromRGBO(12, 23, 79, 1);
                            }
                            return const Color.fromRGBO(12, 23, 79, 1);
                          },
                        ),
                        padding: MaterialStateProperty.all<EdgeInsets>(
                          const EdgeInsets.symmetric(
                              horizontal: 72, vertical: 12),
                        ),
                        shape:
                            MaterialStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18.0),
                          ),
                        ),
                      ),
                      child: const Text('Choose Action'),
                    ),
                  )
                  // Container(
                  //   width: double.infinity,
                  //   height: 45,
                  //   margin: const EdgeInsets.all(10),
                  //   child: OutlinedButton(
                  //     onPressed: () async {
                  //       final url =
                  //           'https://approval.phintraco.com/pdf/project_cost/${data['project_cost_id']}';
                  //       final file = await PDFApi.loadNetwork(url);
                  //       openPDF(context, file);
                  //       openedPdf(data['project_cost_id']);
                  //     },
                  //     style: ButtonStyle(
                  //       side: MaterialStateProperty.all<BorderSide>(
                  //         const BorderSide(
                  //             color: Color.fromRGBO(12, 23, 79, 1)),
                  //       ),
                  //       foregroundColor:
                  //           MaterialStateProperty.resolveWith<Color>(
                  //         (Set<MaterialState> states) {
                  //           if (states.contains(MaterialState.pressed)) {
                  //             return const Color.fromRGBO(12, 23, 79, 1);
                  //           }
                  //           return const Color.fromRGBO(12, 23, 79, 1);
                  //         },
                  //       ),
                  //       padding: MaterialStateProperty.all<EdgeInsets>(
                  //         const EdgeInsets.symmetric(
                  //             horizontal: 72, vertical: 12),
                  //       ),
                  //       shape:
                  //           MaterialStateProperty.all<RoundedRectangleBorder>(
                  //         RoundedRectangleBorder(
                  //           borderRadius: BorderRadius.circular(18.0),
                  //         ),
                  //       ),
                  //     ),
                  //     child: const Text('Show PDF File'),
                  //   ),
                  // ),
                ],
              );
            }
          }),
        ),
        bottomNavigationBar: Obx(() {
          final data = Get.find<ProjectCostController>().transData.value;
          return data['access_approval'] == 'T' &&
                  data['on_confirmation'] == 'F'
              ? SizedBox(
                  height: 100,
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            _confirmationApproval(context, 'APPROVE', transID);
                          },
                          style: ButtonStyle(
                            backgroundColor: MaterialStateProperty.all<Color>(
                              const Color.fromRGBO(12, 23, 79, 1),
                            ),
                            padding: MaterialStateProperty.all<EdgeInsets>(
                              const EdgeInsets.symmetric(
                                  horizontal: 62, vertical: 16),
                            ),
                            shape: MaterialStateProperty.all<
                                RoundedRectangleBorder>(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18.0),
                              ),
                            ),
                          ),
                          child: const Text('Approve'),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            _confirmationApproval(context, 'REJECT', transID);
                          },
                          style: ButtonStyle(
                            side: MaterialStateProperty.all<BorderSide>(
                              const BorderSide(color: Colors.red),
                            ),
                            foregroundColor:
                                MaterialStateProperty.resolveWith<Color>(
                              (Set<MaterialState> states) {
                                if (states.contains(MaterialState.pressed)) {
                                  return Colors.red;
                                }
                                return Colors.red;
                              },
                            ),
                            padding: MaterialStateProperty.all<EdgeInsets>(
                              const EdgeInsets.symmetric(
                                  horizontal: 72, vertical: 16),
                            ),
                            shape: MaterialStateProperty.all<
                                RoundedRectangleBorder>(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18.0),
                              ),
                            ),
                          ),
                          child: const Text('Reject'),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink();
        }),
      ),
    );
  }
}

void openedPdf(transID) {
  var controller = ProjectCostController();
  controller.openedPdf(transID);
}

void openPDF(BuildContext context, File file) => Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => PDFViewerPagePC(file: file)),
    );

void _showActionBottomSheet(
    BuildContext context, String transID, Map<String, dynamic> data) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
    ),
    builder: (BuildContext context) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Choose Action',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 10),
            if (data['access_confirmation'] == 'T')
              if (data['on_confirmation'] == 'T')
                OutlinedButton(
                  onPressed: () {
                    Get.to(() => ConfirmationProcessView(transID: transID))
                        ?.then((result) {
                      if (result == true) {
                        Get.find<ProjectCostController>()
                            .getSingleData(transID);
                      }
                    });
                  },
                  style: ButtonStyle(
                    side: MaterialStateProperty.all<BorderSide>(
                      const BorderSide(color: Color.fromRGBO(12, 23, 79, 1)),
                    ),
                    foregroundColor: MaterialStateProperty.resolveWith<Color>(
                      (Set<MaterialState> states) {
                        if (states.contains(MaterialState.pressed)) {
                          return const Color.fromRGBO(12, 23, 79, 1);
                        }
                        return const Color.fromRGBO(12, 23, 79, 1);
                      },
                    ),
                    padding: MaterialStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(vertical: 14),
                    ),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.0),
                      ),
                    ),
                  ),
                  child: const Text('Confirmation Page'),
                )
              else
                OutlinedButton(
                  onPressed: () {
                    Get.to(() => NewConfirmationView(transID: transID))
                        ?.then((result) {
                      if (result == true) {
                        Get.find<ProjectCostController>()
                            .getSingleData(transID);
                      }
                    });
                  },
                  style: ButtonStyle(
                    side: MaterialStateProperty.all<BorderSide>(
                      const BorderSide(color: Color.fromRGBO(12, 23, 79, 1)),
                    ),
                    foregroundColor: MaterialStateProperty.resolveWith<Color>(
                      (Set<MaterialState> states) {
                        if (states.contains(MaterialState.pressed)) {
                          return const Color.fromRGBO(12, 23, 79, 1);
                        }
                        return const Color.fromRGBO(12, 23, 79, 1);
                      },
                    ),
                    padding: MaterialStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(vertical: 14),
                    ),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.0),
                      ),
                    ),
                  ),
                  child: const Text('Need Confirm'),
                ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Get.to(() => ProjectCostSystemNotesView(transID: transID),
                    transition: Transition.rightToLeft);
              },
              style: ButtonStyle(
                side: MaterialStateProperty.all<BorderSide>(
                  const BorderSide(color: Color.fromRGBO(12, 23, 79, 1)),
                ),
                foregroundColor: MaterialStateProperty.resolveWith<Color>(
                  (Set<MaterialState> states) {
                    if (states.contains(MaterialState.pressed)) {
                      return const Color.fromRGBO(12, 23, 79, 1);
                    }
                    return const Color.fromRGBO(12, 23, 79, 1);
                  },
                ),
                padding: MaterialStateProperty.all<EdgeInsets>(
                  const EdgeInsets.symmetric(vertical: 14),
                ),
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18.0),
                  ),
                ),
              ),
              child: const Text('System Notes'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () async {
                final url =
                    'https://approval.phintraco.com/pdf/project_cost/${data['project_cost_id']}';
                final file = await PDFApi.loadNetwork(url);

                if (file != null) {
                  Navigator.of(context).pop();
                  openPDF(context, file);
                  openedPdf(data['project_cost_id']);
                } else {
                  print('Failed to load PDF');
                }
              },
              style: ButtonStyle(
                side: MaterialStateProperty.all<BorderSide>(
                  const BorderSide(color: Color.fromRGBO(12, 23, 79, 1)),
                ),
                foregroundColor: MaterialStateProperty.resolveWith<Color>(
                  (Set<MaterialState> states) {
                    if (states.contains(MaterialState.pressed)) {
                      return const Color.fromRGBO(12, 23, 79, 1);
                    }
                    return const Color.fromRGBO(12, 23, 79, 1);
                  },
                ),
                padding: MaterialStateProperty.all<EdgeInsets>(
                  const EdgeInsets.symmetric(vertical: 14),
                ),
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18.0),
                  ),
                ),
              ),
              child: const Text('Show PDF File'),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildDataRow(String label, String value) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: Colors.grey,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 8.0),
      Text(
        value,
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );
}

Widget _buildDataRowLink(String label, String value, String detailId) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: Colors.grey,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 8.0),
      Material(
        color: Colors.transparent,
        child: GestureDetector(
          onTap: () {
            Get.to(() => ProjectCostDetailPreviousPage(transID: detailId),
                transition: Transition.rightToLeft);
          },
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ),
    ],
  );
}

void _confirmationApproval(context, action, transID) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext bc) {
      var controller = ProjectCostController();
      return SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    "Are you sure to $action?",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                      icon:
                          const Icon(Icons.cancel, color: Colors.red, size: 25),
                      onPressed: () {
                        Navigator.of(context).pop();
                      }),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller.notes,
                decoration: const InputDecoration(
                  labelText: 'Note for the creator...',
                  border: OutlineInputBorder(),
                ),
                maxLines: 8,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => controller.approval(transID, action),
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(
                      const Color.fromRGBO(12, 23, 79, 1),
                    ),
                    padding: MaterialStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(horizontal: 62, vertical: 16),
                    ),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.0),
                      ),
                    ),
                  ),
                  child: const Text('Confirm'),
                ),
              ),
              const SizedBox(height: 26),
            ],
          ),
        ),
      );
    },
  );
}
