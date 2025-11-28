import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:phintraco_apps/app/modules/budget_cost/views/confirm/confirmation_process_view.dart';
import 'package:phintraco_apps/app/modules/budget_cost/views/confirm/new_confirmation_view.dart';
import 'package:phintraco_apps/app/routes/app_pages.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../attainment/controllers/attainment_pdf_api.dart';
import '../controllers/budget_cost_controller.dart';
import 'budget_cost_detail_previous_view.dart';
import 'budget_cost_pdf_view.dart';
import 'budget_cost_system_notes_view.dart';

class BudgetCostDetailPage extends StatefulWidget {
  final String transID;

  const BudgetCostDetailPage({super.key, required this.transID});

  @override
  _BudgetCostDetailPageState createState() => _BudgetCostDetailPageState();
}

class _BudgetCostDetailPageState extends State<BudgetCostDetailPage> {
  late String transID;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    transID = widget.transID;
    final shouldRefresh =
        ModalRoute.of(context)?.settings.arguments as bool? ?? false;

    if (shouldRefresh) {
      Get.find<BudgetCostController>().getSingleData(transID);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Register the controller with Get
    Get.put<BudgetCostController>(BudgetCostController());
    Get.find<BudgetCostController>().getSingleData(transID);
    initializeDateFormatting("id_ID", null);
    final formatCurrency = NumberFormat.currency(
        symbol: 'IDR ', decimalDigits: 0, locale: 'id_ID');
    final formatDateTime = DateFormat('dd MMMM yyyy', 'id_ID');
    final RefreshController refreshController =
        RefreshController(initialRefresh: false);
    return WillPopScope(
      onWillPop: () async {
        Get.toNamed(Routes.BUDGET_COST);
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
            Get.find<BudgetCostController>().getSingleData(transID);
            refreshController.refreshCompleted();
          },
          child: Obx(() {
            if (Get.find<BudgetCostController>().transData.value.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            } else {
              final data = Get.find<BudgetCostController>().transData.value;
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16.0),
                      children: [
                        _buildDataRow(
                            'BUDGET COST NO', data['bc_no_budget_cost'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('PERIODE', data['bc_periode'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                            'BUSINESS UNIT', data['class_name'] ?? '-'),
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
                        _buildDataRow('DATE', data['bc_date'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('DIBUAT DI', data['bc_dibuat_di'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('REVISION', data['bc_revision'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        if (data['bc_revision'] != null)
                          _buildDataRowLink(
                            'PREVIOUS BUDGET COST',
                            'Click to view',
                            data['old_bc'] ?? '-',
                          ),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('NOTES', data['bc_note'] ?? '-'),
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
                        side: WidgetStateProperty.all<BorderSide>(
                          const BorderSide(
                              color: Color.fromRGBO(12, 23, 79, 1)),
                        ),
                        foregroundColor: WidgetStateProperty.resolveWith<Color>(
                          (Set<WidgetState> states) {
                            if (states.contains(WidgetState.pressed)) {
                              return const Color.fromRGBO(12, 23, 79, 1);
                            }
                            return const Color.fromRGBO(12, 23, 79, 1);
                          },
                        ),
                        padding: WidgetStateProperty.all<EdgeInsets>(
                          const EdgeInsets.symmetric(
                              horizontal: 72, vertical: 12),
                        ),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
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
                  //     onPressed: () {
                  //       Get.to(
                  //           () => BudgetCostSystemNotesView(transID: transID),
                  //           transition: Transition.rightToLeft);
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
                  //     child: const Text('System Notes'),
                  //   ),
                  // ),
                  // Container(
                  //   width: double.infinity,
                  //   height: 45,
                  //   margin: const EdgeInsets.all(10),
                  //   child: OutlinedButton(
                  //     onPressed: () async {
                  //       final url =
                  //           'https://approval.phintraco.com/pdf/budget_cost/${data['budget_cost_id']}';
                  //       final file = await PDFApi.loadNetwork(url);
                  //       openPDF(context, file);
                  //       openedPdf(data['budget_cost_id']);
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
          final data = Get.find<BudgetCostController>().transData.value;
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
                            backgroundColor: WidgetStateProperty.all<Color>(
                              const Color.fromRGBO(12, 23, 79, 1),
                            ),
                            padding: WidgetStateProperty.all<EdgeInsets>(
                              const EdgeInsets.symmetric(
                                  horizontal: 62, vertical: 16),
                            ),
                            shape:
                                WidgetStateProperty.all<RoundedRectangleBorder>(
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
                            side: WidgetStateProperty.all<BorderSide>(
                              const BorderSide(color: Colors.red),
                            ),
                            foregroundColor:
                                WidgetStateProperty.resolveWith<Color>(
                              (Set<WidgetState> states) {
                                if (states.contains(WidgetState.pressed)) {
                                  return Colors.red;
                                }
                                return Colors.red;
                              },
                            ),
                            padding: WidgetStateProperty.all<EdgeInsets>(
                              const EdgeInsets.symmetric(
                                  horizontal: 72, vertical: 16),
                            ),
                            shape:
                                WidgetStateProperty.all<RoundedRectangleBorder>(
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
  var controller = BudgetCostController();
  controller.openedPdf(transID);
}

void openPDF(BuildContext context, File file) => Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => PDFViewerPageBC(file: file)),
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
                        Get.find<BudgetCostController>().getSingleData(transID);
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
                        Get.find<BudgetCostController>().getSingleData(transID);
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
                Get.to(() => BudgetCostSystemNotesView(transID: transID),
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
                    'https://approval.phintraco.com/pdf/budget_cost/${data['budget_cost_id']}';
                final file = await PDFApi.loadNetwork(url);

                if (file != null) {
                  Navigator.of(context).pop();
                  openPDF(context, file);
                  openedPdf(data['budget_cost_id']);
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
            Get.to(() => BudgetCostDetailPreviousPage(transID: detailId),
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
      var controller = BudgetCostController();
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
