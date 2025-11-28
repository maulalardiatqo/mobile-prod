import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/project_cost_detail_view.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/project_cost_pdf_view.dart';
import '../../attainment/controllers/attainment_pdf_api.dart';
import '../controllers/project_cost_controller.dart';
import 'project_cost_system_notes_view.dart';

class ProjectCostDetailPreviousPage extends StatelessWidget {
  final String transID;
  const ProjectCostDetailPreviousPage({super.key, required this.transID});

  @override
  Widget build(BuildContext context) {
    // Register the controller with Get
    Get.find<ProjectCostController>().getPreviousData(transID);
    initializeDateFormatting("id_ID", null);
    final formatCurrency = NumberFormat.currency(
        symbol: 'IDR ', decimalDigits: 0, locale: 'id_ID');
    final formatDateTime = DateFormat('dd MMMM yyyy', 'id_ID');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Previous Project Cost'),
        elevation: 0,
        backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (Get.find<ProjectCostController>().transPrevious.value.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        } else {
          final data = Get.find<ProjectCostController>().transPrevious.value;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    _buildDataRow(
                        'PROJECT COST NO', data['pc_no_project_cost'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('PROJECT COST DATE', data['pc_date'] ?? '-'),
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
                    _buildDataRow('SUBSIDIARY', data['subsidiary_name'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('NAMA PROYEK', data['pc_nama_proyek'] ?? '-'),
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
                        'https://approval.phintraco.com/pdf/project_cost/${data['project_cost_id']}';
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
      MaterialPageRoute(builder: (context) => PDFViewerPagePC(file: file)),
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
            Get.to(() => ProjectCostDetailPage(transID: detailId),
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
