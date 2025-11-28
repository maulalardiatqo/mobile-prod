import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:phintraco_apps/app/modules/attainment/views/attainment_pdf_view.dart';
import 'package:phintraco_apps/app/modules/attainment/views/confirm/confirmation_process_view.dart';
import 'package:phintraco_apps/app/modules/attainment/views/confirm/new_confirmation_view.dart';
import 'package:phintraco_apps/app/modules/attainment/views/filter_view.dart';
import 'package:phintraco_apps/app/routes/app_pages.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../controllers/attainment_controller.dart';
import '../controllers/attainment_pdf_api.dart';
import 'attainment_detail_previous_view.dart';
import 'attainment_system_notes_view.dart';

class AttainmentDetailPage extends StatefulWidget {
  final String attainmentId;

  const AttainmentDetailPage({super.key, required this.attainmentId});

  @override
  _AttainmentDetailPageState createState() => _AttainmentDetailPageState();
}

class _AttainmentDetailPageState extends State<AttainmentDetailPage> {
  late String attainmentId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    attainmentId = widget.attainmentId;
    final shouldRefresh =
        ModalRoute.of(context)?.settings.arguments as bool? ?? false;

    if (shouldRefresh) {
      Get.find<AttainmentController>().getSingleData(attainmentId);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Register the controller with Get
    Get.put<AttainmentController>(AttainmentController());
    Get.find<AttainmentController>().getSingleData(attainmentId);
    initializeDateFormatting("id_ID", null);
    final formatCurrency = NumberFormat.currency(
        symbol: 'IDR ', decimalDigits: 0, locale: 'id_ID');
    final formatDateTime = DateFormat('dd MMMM yyyy', 'id_ID');
    final RefreshController refreshController =
        RefreshController(initialRefresh: false);
    return WillPopScope(
      onWillPop: () async {
        Get.toNamed(Routes.ATTAINMENT);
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
            Get.find<AttainmentController>().getSingleData(attainmentId);
            refreshController.refreshCompleted();
          },
          child: Obx(() {
            if (Get.find<AttainmentController>().attainmentData.value.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            } else {
              final data =
                  Get.find<AttainmentController>().attainmentData.value;
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16.0),
                      children: [
                        _buildDataRow('AF NO AF', data['af_no_af'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('AF NAME', data['af_name'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('AF DATE', data['af_date'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                            'AF POSITION', data['af_position'] ?? '-'),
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
                        _buildDataRow('CLASS NAME', data['class_name'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('REVISION', data['af_revision'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        if (data['af_revision'] != null)
                          _buildDataRowLink(
                            'PREVIOUS AF',
                            'Click to view',
                            data['old_af'] ?? '-',
                          ),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                          'PO NUMBER/DATE',
                          data['af_po_number'] ?? '-',
                        ),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('CUSTOMER PROJECT NAME',
                            data['af_customer_project_name'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('PROJECT WINNING DATE (ORALLY)',
                            data['af_project_winning_date'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('PO OR APPOINTMENT DATE',
                            data['af_po_or_ap_date'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('HANDOVER TO DELIVERY TEAMS DATE',
                            data['af_handover_to_delvery_date'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('LAST COF CALCULATION RUN',
                            data['af_last_run_cof'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow('PRJ. START DATE',
                            data['af_prj_start_date'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                            'PRJ. DURATION', data['af_prj_duration'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                            'PRJ. DEADLINE', data['af_prj_deadline'] ?? '-'),
                        const Divider(
                          color: Color(0xffeeeeee),
                          thickness: 1.0,
                        ),
                        _buildDataRow(
                            'PROJECT AMOUNT',
                            formatCurrency.format(
                                double.tryParse(data['af_project_amount']) ??
                                    0)),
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
                        _buildDataRow('NOTES', data['af_notes'] ?? '-'),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 45,
                    margin: const EdgeInsets.all(10),
                    child: OutlinedButton(
                      onPressed: () {
                        _showActionBottomSheet(context, attainmentId,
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
                  //     onPressed: () {
                  //       Get.to(() => SystemNotesView(attainmentId: attainmentId),
                  //           transition: Transition.rightToLeft);
                  //     },
                  //     style: ButtonStyle(
                  //       side: MaterialStateProperty.all<BorderSide>(
                  //         const BorderSide(color: Color.fromRGBO(12, 23, 79, 1)),
                  //       ),
                  //       foregroundColor: MaterialStateProperty.resolveWith<Color>(
                  //         (Set<MaterialState> states) {
                  //           if (states.contains(MaterialState.pressed)) {
                  //             return const Color.fromRGBO(12, 23, 79, 1);
                  //           }
                  //           return const Color.fromRGBO(12, 23, 79, 1);
                  //         },
                  //       ),
                  //       padding: MaterialStateProperty.all<EdgeInsets>(
                  //         const EdgeInsets.symmetric(horizontal: 72, vertical: 12),
                  //       ),
                  //       shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  //         RoundedRectangleBorder(
                  //           borderRadius: BorderRadius.circular(18.0),
                  //         ),
                  //       ),
                  //     ),
                  //     child: const Text('Need Confirm'),
                  //   ),
                  // ),
                  // Container(
                  //   width: double.infinity,
                  //   height: 45,
                  //   margin: const EdgeInsets.all(10),
                  //   child: OutlinedButton(
                  //     onPressed: () {
                  //       Get.to(() => SystemNotesView(attainmentId: attainmentId),
                  //           transition: Transition.rightToLeft);
                  //     },
                  //     style: ButtonStyle(
                  //       side: MaterialStateProperty.all<BorderSide>(
                  //         const BorderSide(color: Color.fromRGBO(12, 23, 79, 1)),
                  //       ),
                  //       foregroundColor: MaterialStateProperty.resolveWith<Color>(
                  //         (Set<MaterialState> states) {
                  //           if (states.contains(MaterialState.pressed)) {
                  //             return const Color.fromRGBO(12, 23, 79, 1);
                  //           }
                  //           return const Color.fromRGBO(12, 23, 79, 1);
                  //         },
                  //       ),
                  //       padding: MaterialStateProperty.all<EdgeInsets>(
                  //         const EdgeInsets.symmetric(horizontal: 72, vertical: 12),
                  //       ),
                  //       shape: MaterialStateProperty.all<RoundedRectangleBorder>(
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
                  //           'https://approval.phintraco.com/pdf/attainment/${data['af_head_id']}';
                  //       final file = await PDFApi.loadNetwork(url);
                  //       openPDF(context, file);
                  //       openedPdf(data['af_head_id']);
                  //     },
                  //     style: ButtonStyle(
                  //       side: MaterialStateProperty.all<BorderSide>(
                  //         const BorderSide(color: Color.fromRGBO(12, 23, 79, 1)),
                  //       ),
                  //       foregroundColor: MaterialStateProperty.resolveWith<Color>(
                  //         (Set<MaterialState> states) {
                  //           if (states.contains(MaterialState.pressed)) {
                  //             return const Color.fromRGBO(12, 23, 79, 1);
                  //           }
                  //           return const Color.fromRGBO(12, 23, 79, 1);
                  //         },
                  //       ),
                  //       padding: MaterialStateProperty.all<EdgeInsets>(
                  //         const EdgeInsets.symmetric(horizontal: 72, vertical: 12),
                  //       ),
                  //       shape: MaterialStateProperty.all<RoundedRectangleBorder>(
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
          final data = Get.find<AttainmentController>().attainmentData.value;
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
                            _confirmationApproval(
                                context, 'APPROVE', attainmentId);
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
                            _confirmationApproval(
                                context, 'REJECT', attainmentId);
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
                                  horizontal: 70, vertical: 16),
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

void openedPdf(attainmentId) {
  var controller = AttainmentController();
  controller.openedPdf(attainmentId);
}

void openPDF(BuildContext context, File file) => Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => PDFViewerPage(file: file)),
    );

void _showActionBottomSheet(
    BuildContext context, String attainmentId, Map<String, dynamic> data) {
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
                    Get.to(() =>
                            ConfirmationProcessView(attainmentId: attainmentId))
                        ?.then((result) {
                      if (result == true) {
                        Get.find<AttainmentController>()
                            .getSingleData(attainmentId);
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
                    Get.to(() =>
                            NewConfirmationView(attainmentId: attainmentId))
                        ?.then((result) {
                      if (result == true) {
                        // Refresh the detail page data when returning from the confirmation page
                        Get.find<AttainmentController>()
                            .getSingleData(attainmentId);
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
                Get.to(() => SystemNotesView(attainmentId: attainmentId),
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
                    'https://approval.phintraco.com/pdf/attainment/${data['af_head_id']}';
                final file = await PDFApi.loadNetwork(url);

                if (file != null) {
                  Navigator.of(context).pop();
                  openPDF(context, file);
                  openedPdf(data['af_head_id']);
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
            Get.to(() => AttainmentDetailPreviousPage(attainmentId: detailId),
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

void _confirmationApproval(context, action, attainmentId) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext bc) {
      var controller = AttainmentController();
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
                  onPressed: () => controller.approval(attainmentId, action),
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
