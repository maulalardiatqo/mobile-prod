import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:phintraco_apps/app/modules/attainment/views/attainment_pdf_view.dart';

import '../controllers/attainment_controller.dart';
import '../controllers/attainment_pdf_api.dart';
import 'attainment_detail_view.dart';
import 'attainment_system_notes_view.dart';

class AttainmentDetailPreviousPage extends StatelessWidget {
  final String attainmentId;
  const AttainmentDetailPreviousPage({super.key, required this.attainmentId});

  @override
  Widget build(BuildContext context) {
    // Register the controller with Get
    Get.find<AttainmentController>().getPreviousData(attainmentId);
    initializeDateFormatting("id_ID", null);
    final formatCurrency = NumberFormat.currency(
        symbol: 'IDR ', decimalDigits: 0, locale: 'id_ID');
    final formatDateTime = DateFormat('dd MMMM yyyy', 'id_ID');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Previous AF'),
        elevation: 0,
        backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (Get.find<AttainmentController>().attainmentPrevious.value.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        } else {
          final data =
              Get.find<AttainmentController>().attainmentPrevious.value;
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
                    _buildDataRow('AF POSITION', data['af_position'] ?? '-'),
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
                    _buildDataRow(
                        'PRJ. START DATE', data['af_prj_start_date'] ?? '-'),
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
                            double.tryParse(data['af_project_amount']) ?? 0)),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('SUBSIDIARY', data['subsidiary_name'] ?? '-'),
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
                      const EdgeInsets.symmetric(horizontal: 72, vertical: 12),
                    ),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.0),
                      ),
                    ),
                  ),
                  child: const Text('System Notes'),
                ),
              ),
              Container(
                width: double.infinity,
                height: 45,
                margin: const EdgeInsets.all(10),
                child: OutlinedButton(
                  onPressed: () async {
                    final url =
                        'https://approval.phintraco.com/pdf/attainment/${data['af_head_id']}';
                    final file = await PDFApi.loadNetwork(url);
                    openPDF(context, file);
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
                      const EdgeInsets.symmetric(horizontal: 72, vertical: 16),
                    ),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18.0),
                      ),
                    ),
                  ),
                  child: const Text('Show PDF File'),
                ),
              ),
            ],
          );
        }
      }),
    );
  }
}

void openPDF(BuildContext context, File file) => Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => PDFViewerPage(file: file)),
    );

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
            Get.to(() => AttainmentDetailPage(attainmentId: detailId),
                transition: Transition.rightToLeft, preventDuplicates: false);
          },
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ),
    ],
  );
}
