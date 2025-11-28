import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:phintraco_apps/app/modules/project_cost/views/project_cost_detail_view.dart';
import 'package:sp_util/sp_util.dart';

import 'app/modules/bill/views/bill_detail_view.dart';
import 'app/modules/entertain/views/entertain_detail_view.dart';
import 'app/modules/budget_cost/views/budget_cost_detail_view.dart';
import 'app/modules/attainment/views/attainment_detail_view.dart';
import 'app/routes/app_pages.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  final detailId = message.data['order_id'];
  final modul = message.data['type'];
  if (detailId != null) {
    if (modul == 'attainment') {
      await Get.to(() => AttainmentDetailPage(
            attainmentId: detailId,
          ));
    } else if (modul == 'project_cost') {
      await Get.to(() => ProjectCostDetailPage(
            transID: detailId,
          ));
    } else if (modul == 'budget_cost') {
      await Get.to(() => BudgetCostDetailPage(
            transID: detailId,
          ));
    } else if (modul == 'bill') {
      await Get.to(() => BillDetailPage(
            transID: detailId,
          ));
    } else if (modul == 'entertain') {
      await Get.to(() => EntertainDetailPage(
            transID: detailId,
          ));
    }
  }
}

Future<void> requestNotificationPermission() async {
  var status = await Permission.notification.status;
  if (status.isDenied) {
    await Permission.notification.request();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SpUtil.getInstance();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseMessaging.instance.getToken().then((value) {
    print('token $value');
  });

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print("Received message in foreground: ${message.notification?.title}");

    // Check if the notification is present
    if (message.notification != null && message.notification!.title != null) {
      RemoteNotification notification = message.notification!;

      // Optionally add a small delay before showing the dialog
      Future.delayed(Duration(milliseconds: 100), () {
        print(
            "Showing dialog with title: ${notification.title}, body: ${notification.body}");

        Get.defaultDialog(
          title: notification.title!,
          content: Text(notification.body!),
          textConfirm: "OK",
          contentPadding: const EdgeInsets.all(10),
          titlePadding: const EdgeInsets.all(10),
          confirmTextColor: Colors.white,
          onConfirm: () {
            Get.back();
          },
        );
      });
    } else {
      print("Notification object is null");
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    final detailId = message.data['order_id'];
    final modul = message.data['type'];
    if (detailId != null && modul != null) {
      if (modul == 'attainment') {
        Get.to(() => AttainmentDetailPage(
              attainmentId: detailId,
            ));
      } else if (modul == 'project_cost') {
        Get.to(() => ProjectCostDetailPage(
              transID: detailId,
            ));
      } else if (modul == 'budget_cost') {
        Get.to(() => BudgetCostDetailPage(
              transID: detailId,
            ));
      } else if (modul == 'bill') {
        Get.to(() => BillDetailPage(
              transID: detailId,
            ));
      } else if (modul == 'entertain') {
        Get.to(() => EntertainDetailPage(
              transID: detailId,
            ));
      }
    }
  });

  runApp(
    GetMaterialApp(
      title: "Application",
      initialRoute: (SpUtil.getBool('isLogin', defValue: false)!
          ? Routes.HOME
          : Routes.LOGIN),
      getPages: AppPages.routes,
      builder: EasyLoading.init(),
      debugShowCheckedModeBanner: false,
    ),
  );
}
