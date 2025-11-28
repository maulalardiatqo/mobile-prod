import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../controllers/attainment_controller.dart';
import 'attainment_detail_view.dart';
import 'package:intl/intl.dart';

class SystemNotesView extends GetView<AttainmentController> {
  // const SystemNotesView({Key? key}) : super(key: key);
  final String attainmentId;
  const SystemNotesView({Key? key, required this.attainmentId})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    final attainmentController = Get.find<AttainmentController>();
    attainmentController.getSystemNotes(attainmentId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Notes'),
        backgroundColor: Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey),
                  ),
                ),
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  'System Notes Body Information',
                  style: TextStyle(
                    color: Colors.blueGrey[700],
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Obx(() {
                if (attainmentController.isLoading.value) {
                  return Center(child: CircularProgressIndicator());
                } else {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Obx(() {
                      var attainmentController =
                          Get.find<AttainmentController>();
                      final headerSystemNotes =
                          attainmentController.headerSystemNotes;

                      if (headerSystemNotes.isEmpty) {
                        return Center(child: Text('No data available'));
                      }
                      var listLogs =
                          attainmentController.headerSystemNotes.toList();

                      var filteredRows = <DataRow>[];

                      for (var rowData in listLogs) {
                        for (var field in rowData.keys) {
                          if (field.startsWith('old_') &&
                              rowData
                                  .containsKey('new_${field.substring(4)}')) {
                            var values = rowData[field];
                            var newValue = rowData['new_${field.substring(4)}'];
                            if (values != newValue) {
                              var formattedValues = values.toString();
                              var formattedNewValue = newValue.toString();

                              if (field.contains('amount')) {
                                var numberFormat = NumberFormat.currency(
                                    locale: 'id_IDR', symbol: 'Rp. ');
                                formattedValues = numberFormat
                                    .format(double.parse(values.toString()));
                                formattedNewValue = numberFormat
                                    .format(double.parse(newValue.toString()));
                              }

                              filteredRows.add(DataRow(
                                cells: [
                                  DataCell(Text(
                                    field
                                        .substring(4)
                                        .replaceAll('_', ' ')
                                        .toUpperCase(),
                                  )),
                                  DataCell(Text(formattedValues)),
                                  DataCell(Text(formattedNewValue)),
                                  DataCell(
                                      Text(rowData['created_at'].toString())),
                                  DataCell(
                                      Text(rowData['created_by'].toString())),
                                ],
                              ));
                            }
                          }
                        }
                      }

                      return SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: DataTable(
                          dataRowColor: MaterialStateColor.resolveWith(
                              (states) => Colors.white),
                          columns: [
                            DataColumn(label: Text('Field')),
                            DataColumn(label: Text('Old Value')),
                            DataColumn(label: Text('New Value')),
                            DataColumn(label: Text('Action On')),
                            DataColumn(label: Text('Action By')),
                          ],
                          rows: filteredRows,
                        ),
                      );
                    }),
                  );
                }
              }),
              SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey),
                  ),
                ),
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  'System Notes Sublist Information',
                  style: TextStyle(
                    color: Colors.blueGrey[700],
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Obx(() {
                if (attainmentController.isLoading.value) {
                  return Center(child: CircularProgressIndicator());
                } else {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Obx(() {
                      final sublistSystemNotes =
                          attainmentController.sublistSystemNotes;

                      if (sublistSystemNotes.isEmpty) {
                        return Center(child: Text('No data available'));
                      }

                      List<DataRow> rows = [];

                      for (var rowData in sublistSystemNotes) {
                        final itemName = rowData['old_afd_item_af'];

                        rowData.forEach((key, value) {
                          if (key.startsWith('old_')) {
                            final fieldName = key.substring(4);
                            final newValueKey = 'new_$fieldName';
                            final oldValue = value;
                            final newValue = rowData[newValueKey];

                            if (oldValue != newValue) {
                              String formattedOldValue = oldValue.toString();
                              String formattedNewValue = newValue.toString();

                              if (fieldName.contains('persentase')) {
                                double? parsedOldValue = oldValue != null
                                    ? double.tryParse(oldValue)
                                    : null;
                                double? parsedNewValue = newValue != null
                                    ? double.tryParse(newValue)
                                    : null;

                                if (parsedOldValue != null) {
                                  formattedOldValue = (parsedOldValue * 100)
                                          .toStringAsFixed(2) +
                                      '%';
                                }
                                if (parsedNewValue != null) {
                                  formattedNewValue = (parsedNewValue * 100)
                                          .toStringAsFixed(2) +
                                      '%';
                                }
                              } else if (fieldName.contains('amount')) {
                                final parsedOldValue =
                                    double.tryParse(oldValue.toString());
                                final parsedNewValue =
                                    double.tryParse(newValue.toString());
                                if (parsedOldValue != null &&
                                    parsedNewValue != null) {
                                  final currencyFormatter =
                                      NumberFormat.currency(
                                          locale: 'id_ID',
                                          symbol: 'Rp. ',
                                          decimalDigits: 2);
                                  formattedOldValue =
                                      currencyFormatter.format(parsedOldValue);
                                  formattedNewValue =
                                      currencyFormatter.format(parsedNewValue);
                                }
                              }

                              rows.add(DataRow(
                                cells: [
                                  DataCell(Text(itemName)),
                                  DataCell(Text(fieldName
                                      .replaceAll('_', ' ')
                                      .toUpperCase())),
                                  DataCell(Text(formattedOldValue)),
                                  DataCell(Text(formattedNewValue)),
                                  DataCell(Text(rowData['created_at'])),
                                  DataCell(Text(rowData['created_by'])),
                                ],
                              ));
                            }
                          }
                        });
                      }

                      if (rows.isEmpty) {
                        return Center(child: Text('No data available'));
                      }

                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: [
                            DataColumn(label: Text('Item Name')),
                            DataColumn(label: Text('Field')),
                            DataColumn(label: Text('Old Value')),
                            DataColumn(label: Text('New Value')),
                            DataColumn(label: Text('Created At')),
                            DataColumn(label: Text('Created By')),
                          ],
                          rows: rows,
                        ),
                      );
                    }),
                  );
                }
              }),
            ],
          ),
        ),
      ),
    );
  }
}

String formatCurrency(double value) {
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'IDR');
  return currencyFormat.format(value).replaceAll('.00', '');
}
