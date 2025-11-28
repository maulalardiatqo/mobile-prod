import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../../attainment/controllers/attainment_pdf_api.dart';
import '../controllers/budget_cost_controller.dart';
import 'budget_cost_detail_view.dart';
import 'budget_cost_pdf_view.dart';
import 'budget_cost_system_notes_view.dart';

class BudgetCostDetailPreviousPage extends StatelessWidget {
  final String transID;
  const BudgetCostDetailPreviousPage({super.key, required this.transID});

  @override
  Widget build(BuildContext context) {
    // Register the controller with Get
    Get.find<BudgetCostController>().getPreviousData(transID);
    initializeDateFormatting("id_ID", null);
    final formatCurrency = NumberFormat.currency(
        symbol: 'IDR ', decimalDigits: 0, locale: 'id_ID');
    final formatDateTime = DateFormat('dd MMMM yyyy', 'id_ID');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Previous Budget Cost'),
        elevation: 0,
        backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (Get.find<BudgetCostController>().transPrevious.value.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        } else {
          final data = Get.find<BudgetCostController>().transPrevious.value;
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
                    _buildDataRow('BUSINESS UNIT', data['class_name'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('SUBSIDIARY', data['subsidiary_name'] ?? '-'),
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
                        'https://approval.phintraco.com/pdf/budget_cost/${data['budget_cost_id']}';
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
      MaterialPageRoute(builder: (context) => PDFViewerPageBC(file: file)),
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
            Get.to(() => BudgetCostDetailPage(transID: detailId),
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
