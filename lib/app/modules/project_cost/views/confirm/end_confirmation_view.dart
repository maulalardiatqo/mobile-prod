import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/project_cost_detail_view.dart';

class EndConfirmationView extends StatelessWidget {
  final String transID;

  const EndConfirmationView({super.key, required this.transID});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmation Ended'),
        backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'The confirmation has been ended.',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navigate back and refresh the detail page
                Get.off(() => ProjectCostDetailPage(transID: transID));
              },
              child: const Text('Back to Transaction Page'),
            ),
          ],
        ),
      ),
    );
  }
}
