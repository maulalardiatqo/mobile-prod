import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../../attainment/controllers/attainment_pdf_api.dart';
import '../controllers/entertain_controller.dart';
import 'entertain_detail_view.dart';
import 'entertain_pdf_view.dart';
import 'entertain_system_notes_view.dart';

class EntertainDetailPreviousPage extends StatelessWidget {
  final String transID;
  const EntertainDetailPreviousPage({super.key, required this.transID});

  @override
  Widget build(BuildContext context) {
    // Register the controller with Get
    Get.find<EntertainController>().getPreviousData(transID);
    initializeDateFormatting("id_ID", null);
    final formatCurrency = NumberFormat.currency(
        symbol: 'IDR ', decimalDigits: 0, locale: 'id_ID');
    final formatDateTime = DateFormat('dd MMMM yyyy', 'id_ID');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Previous Claim Expense'),
        elevation: 0,
        backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (Get.find<EntertainController>().transPrevious.value.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        } else {
          final data = Get.find<EntertainController>().transPrevious.value;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    _buildDataRow('REF NO', data['pb_ref_no'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('DATE', data['pb_date'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('VENDOR', data['vendor_name'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('CURRENCY', data['currency_name'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow(
                        'PROJECT SEGMENT', data['project_segmen_name'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow(
                        'SUBSIDIARY', data['subsidiary_legal_name'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('CLASS', data['class_name'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow(
                        'JENIS TRANSAKSI', data['jenis_transaksi_name'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow(
                        'KATEGORI PO', data['kategori_po_name'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('ACCOUNT', data['account_name'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('NO REKENING', data['pb_no_rek'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow(
                        'DIBAYAR KEPADA', data['pb_diserahkan_kepada'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow(
                        'TANGGAL ESTIMASI', data['pb_tgl_estimasi'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('REVISION', data['pb_revision'] ?? '-'),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    if (data['pb_revision'] != null)
                      _buildDataRowLink(
                        'PREVIOUS BILL',
                        'Click to view',
                        data['old_pb'] ?? '-',
                      ),
                    const Divider(
                      color: Color(0xffeeeeee),
                      thickness: 1.0,
                    ),
                    _buildDataRow('MEMO', data['pb_keperluan'] ?? '-'),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                height: 45,
                margin: const EdgeInsets.all(10),
                child: OutlinedButton(
                  onPressed: () {
                    Get.to(() => EntertainSystemNotesView(transID: transID),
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
                        'https://approval.phintraco.com/pdf/bill/${data['pb_head_id']}';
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
      MaterialPageRoute(
          builder: (context) => PDFViewerPageEntertain(file: file)),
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
            Get.to(() => EntertainDetailPage(transID: detailId),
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
