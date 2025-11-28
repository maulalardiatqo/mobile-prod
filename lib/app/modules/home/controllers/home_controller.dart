import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';

import '../../../data/home_provider_provider.dart';
import '../../../routes/app_pages.dart';

class HomeController extends GetxController with WidgetsBindingObserver {
  var totalNeedApproveAf = "0".obs;
  var totalNeedApprovePc = "0".obs;
  var totalNeedApproveBc = "0".obs;
  var totalNeedApprovePb = "0".obs;
  var totalNeedApproveEn = "0".obs;
  var totalNeedApprovePo = "0".obs;
  var totalConfirmAf = "0".obs;
  var totalConfirmPc = "0".obs;
  var totalConfirmBc = "0".obs;
  var totalConfirmPb = "0".obs;
  var totalConfirmEn = "0".obs;
  var sessionUsr = "".obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    checkSessionLogin();
    fetchAllData();
    Get.routing.obs.listen((routing) {
      if (routing?.current == Routes.HOME) {
        fetchAllData();
      }
    });
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && Get.currentRoute == Routes.HOME) {
      fetchAllData();
    }
  }

  void fetchAllData() {
    getDataMenuAf();
    getDataMenuBc();
    getDataMenuPc();
    getDataMenuPb();
    getDataMenuEn();
  }

  void logout() async {
    EasyLoading.show(status: 'Please wait...');
    var userId = SpUtil.getString('user_id')!;
    var data = {"user_id": userId, "status": "logout"};
    // print(data);
    HomeProviderProvider().logout(data).then((value) {
      var responseBody = value.body;
      var message = responseBody['message'];
      if (value.statusCode == 200) {
        SpUtil.clear();
        Get.offAllNamed(Routes.LOGIN);
      } else {
        Get.snackbar("Failed", message,
            backgroundColor: Colors.red, colorText: Colors.white);
      }
      EasyLoading.dismiss();
    });
  }

  void destroy() async {
    EasyLoading.show(status: 'Please wait...');
    var userId = SpUtil.getString('user_id')!;
    var data = {"user_id": userId, "status": "destroy"};
    // print(data);
    HomeProviderProvider().logout(data).then((value) {
      var responseBody = value.body;
      var message = responseBody['message'];
      if (value.statusCode == 200) {
        SpUtil.clear();
        Get.offAllNamed(Routes.LOGIN);
      } else {
        Get.snackbar("Failed", message,
            backgroundColor: Colors.red, colorText: Colors.white);
      }
      EasyLoading.dismiss();
    });
  }

  void checkSessionLogin() async {
    try {
      var value = await HomeProviderProvider().checkSessionLogin();
      var responseBody = value.body;
      sessionUsr.value = responseBody['data'].toString();
      print("session id result ${SpUtil.getString('session_id')} ");
      if (sessionUsr.value != SpUtil.getString('session_id')!) {
        Get.dialog(
          AlertDialog(
            title: const Text(
              'Your session has ended, this account is logged in on another device. Please login again to use on this device.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  destroy();
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      print('Error checking session login: $e');
      Get.snackbar(
        'Error',
        'Failed to check session login. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void getDataMenuAf() async {
    try {
      var value = await HomeProviderProvider().getDataAf();
      var responseBody = value.body;
      totalNeedApproveAf.value = responseBody['total_data'].toString();
      totalConfirmAf.value = responseBody['active_confirm'].toString();
      print('totalConfirmAf: $totalConfirmAf');
    } catch (e) {
      print('Error fetching data: $e');
      Get.snackbar(
        'Error',
        'Failed to load data. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void getDataMenuBc() async {
    try {
      var value = await HomeProviderProvider().getDataBc();
      var responseBody = value.body;
      totalNeedApproveBc.value = responseBody['total_data'].toString();
      totalConfirmBc.value = responseBody['active_confirm'].toString();
    } catch (e) {
      print('Error fetching data: $e');
      Get.snackbar(
        'Error',
        'Failed to load data. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void getDataMenuPc() async {
    try {
      var value = await HomeProviderProvider().getDataPc();
      var responseBody = value.body;
      totalNeedApprovePc.value = responseBody['total_data'].toString();
      totalConfirmPc.value = responseBody['active_confirm'].toString();
    } catch (e) {
      print('Error fetching data: $e');
      Get.snackbar(
        'Error',
        'Failed to load data. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void getDataMenuPb() async {
    try {
      var value = await HomeProviderProvider().getDataPb();
      var responseBody = value.body;
      totalNeedApprovePb.value = responseBody['total_data'].toString();
      totalConfirmPb.value = responseBody['active_confirm'].toString();
    } catch (e) {
      print('Error fetching data: $e');
      Get.snackbar(
        'Error',
        'Failed to load data. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void getDataMenuEn() async {
    try {
      var value = await HomeProviderProvider().getDataEn();
      var responseBody = value.body;
      totalNeedApproveEn.value = responseBody['total_data'].toString();
      totalConfirmEn.value = responseBody['active_confirm'].toString();
    } catch (e) {
      print('Error fetching data: $e');
      Get.snackbar(
        'Error',
        'Failed to load data. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
