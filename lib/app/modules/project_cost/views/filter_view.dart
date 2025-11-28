import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintraco_apps/app/modules/project_cost/controllers/project_cost_controller.dart';

class FilterView extends StatelessWidget {
  const FilterView({Key? key}) : super(key: key);

  void _resetFilters(ProjectCostController controller) {
    controller.searchController.clear();
    controller.startRangeController.clear();
    controller.endRangeController.clear();
    controller.selectedSubsidiaries.clear();
  }

  @override
  Widget build(BuildContext context) {
    final ProjectCostController controller = Get.put(ProjectCostController());
    final NumberFormat numberFormat = NumberFormat("#,##0", "en_US");
    String lastText = "";

    void _formatNumber(TextEditingController textController) {
      final String currentText = textController.text;
      final TextSelection currentSelection = textController.selection;

      // Remove commas to get the unformatted number
      final String unformattedText = currentText.replaceAll(',', '');
      final int cursorPosition = currentSelection.baseOffset;

      if (unformattedText.isNotEmpty) {
        final int? number = int.tryParse(unformattedText);
        if (number != null) {
          final String formattedText = numberFormat.format(number);

          // Adjust cursor position based on added commas
          int newCursorPosition = cursorPosition + (formattedText.length - currentText.length);

          // Ensure the cursor position is within bounds
          newCursorPosition = newCursorPosition.clamp(0, formattedText.length);

          // Update the text controller value
          textController.value = TextEditingValue(
            text: formattedText,
            selection: TextSelection.collapsed(offset: newCursorPosition),
          );
        }
      } else {
        // Allow complete deletion when the field is empty
        textController.value = TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 0),
        );
      }
    }

    // Add listeners to format input
    controller.startRangeController.addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formatNumber(controller.startRangeController);
      });
    });

    controller.endRangeController.addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formatNumber(controller.endRangeController);
      });
    });

    if (controller.subsidiaries.isEmpty) {
      controller.fetchSubsidiaries();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter Data'),
        elevation: 0,
        backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller.startRangeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Start Range',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: controller.endRangeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'End Range',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    if (controller.subsidiaries.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    } else {
                      return Column(
                        children: controller.subsidiaries.map((subsidiary) {
                          return CheckboxListTile(
                            title: Text(subsidiary['ns_legal_name']),
                            value: controller.selectedSubsidiaries.contains(
                              int.parse(subsidiary['ns_id']),
                            ),
                            onChanged: (bool? value) {
                              if (value == true) {
                                controller.selectedSubsidiaries.add(
                                  int.parse(subsidiary['ns_id']),
                                );
                              } else {
                                controller.selectedSubsidiaries.remove(
                                  int.parse(subsidiary['ns_id']),
                                );
                              }
                            },
                          );
                        }).toList(),
                      );
                    }
                  }),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _resetFilters(controller); // Reset filters
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(
                        Colors.red, // Color for reset button
                      ),
                      padding: MaterialStateProperty.all<EdgeInsets>(
                        const EdgeInsets.symmetric(
                            horizontal: 62, vertical: 16),
                      ),
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18.0),
                        ),
                      ),
                    ),
                    child: const Text('Reset Filters'),
                  ),
                ),
                const SizedBox(height: 8), // Space between buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back(); // Navigate back to the previous page
                      controller.page = 1; // Reset to first page
                      controller.getData(); // Fetch new data
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(
                        const Color.fromRGBO(12, 23, 79, 1),
                      ),
                      padding: MaterialStateProperty.all<EdgeInsets>(
                        const EdgeInsets.symmetric(
                            horizontal: 62, vertical: 16),
                      ),
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18.0),
                        ),
                      ),
                    ),
                    child: const Text('Apply Filters'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
