import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintraco_apps/app/modules/attainment/views/attainment_detail_view.dart';

class EndConfirmationView extends StatelessWidget {
  final String attainmentId;

  const EndConfirmationView({super.key, required this.attainmentId});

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
                Get.off(() => AttainmentDetailPage(attainmentId: attainmentId));
              },
              child: const Text('Back to Transaction Page'),
            ),
          ],
        ),
      ),
    );
  }
}
