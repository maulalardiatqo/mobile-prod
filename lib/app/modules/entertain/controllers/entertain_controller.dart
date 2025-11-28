import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:sp_util/sp_util.dart';
import 'package:phintraco_apps/app/data/login_provider.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../../../data/entertain_provider.dart';
import '../../../data/home_provider_provider.dart';
import '../../../routes/app_pages.dart';

class EntertainController extends GetxController {
  TextEditingController txtID = TextEditingController();
  TextEditingController notes = TextEditingController();
  TextEditingController txtStatus = TextEditingController();
  TextEditingController startRangeController = TextEditingController();
  TextEditingController endRangeController = TextEditingController();
  late TextEditingController searchController;
  var selectedSubsidiaries = <int>[].obs;
  var listData = <dynamic>[].obs;
  var sessionUsr = "".obs;
  RxList<Map<String, dynamic>> subsidiaries = <Map<String, dynamic>>[].obs;
  int page = 1;
  int perPage = 10;
  List<Map<String, dynamic>> sublistSystemNotes = <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> headerSystemNotes = <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> attachmentList = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  Rx<Map<String, dynamic>> transData = Rx<Map<String, dynamic>>({});
  Rx<Map<String, dynamic>> transPrevious = Rx<Map<String, dynamic>>({});
  var totalConfirmEn = "0".obs;

  @override
  void onInit() {
    searchController = TextEditingController();
    checkToken();
    checkSessionLogin();
    getData();
    super.onInit();
  }

  void checkToken() async {
    await FirebaseMessaging.instance.getToken().then((value) {
      print(value);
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

  void getData() async {
    try {
      EasyLoading.show(status: 'Please wait...');
      String startRangeNumeric = startRangeController.text.replaceAll(',', '');
      String endRangeNumeric = endRangeController.text.replaceAll(',', '');

      print("filterr start : $startRangeNumeric | end : $endRangeNumeric ");
      await EntertainProvider()
          .getData(
        page,
        perPage,
        searchController.text,
        selectedSubsidiaries,
        startRangeNumeric,
        endRangeNumeric,
      )
          .then((Response response) {
        if (response.statusCode == 200) {
          var responseBody = response.body;
          var data = responseBody['data'];
          totalConfirmEn.value = responseBody['active_confirm'].toString();
          EasyLoading.dismiss();
          if (page == 1) {
            listData.assignAll(data);
          } else {
            listData.addAll(data);
          }
        }
      });
    } catch (e) {
      print('Error fetching data: $e');
      Get.snackbar(
        'Error',
        'Failed to load data. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void getMoreData() async {
    try {
      isLoading.value = true;
      await EntertainProvider()
          .getData(
        page,
        perPage,
        searchController.text,
        selectedSubsidiaries,
        startRangeController.text,
        endRangeController.text,
      )
          .then((Response response) {
        if (response.statusCode == 200) {
          var responseBody = response.body;
          var data = responseBody['data'];
          listData.addAll(data);
        }
        isLoading.value = false;
      });
    } catch (e) {
      print('Error fetching data: $e');
      Get.snackbar(
        'Error',
        'Failed to load data. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void getSystemNotes(String transID) {
    try {
      isLoading.value = true;
      EasyLoading.show(status: 'Please wait...');
      EntertainProvider().getSystemNotes(transID).then((Response response) {
        try {
          if (response.statusCode == 200) {
            var responseBody = Map<String, dynamic>.from(response.body);
            var data =
                List<Map<String, dynamic>>.from(responseBody['data'] ?? []);
            var sublist =
                List<Map<String, dynamic>>.from(responseBody['sublist'] ?? []);
            // headerSystemNotes.clear();
            headerSystemNotes.assignAll(data);
            sublistSystemNotes.assignAll(sublist);
          }
        } catch (e, stackTrace) {
          print('Error: $e');
          print('Stack trace: $stackTrace');
        } finally {
          isLoading.value = false; // Set isLoading to false after loading data
          EasyLoading.dismiss();
        }
      });
    } catch (e) {
      print('Error fetching data: $e');
      Get.snackbar(
        'Error',
        'Failed to load data. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void getAttachment(String transID) {
    isLoading.value = true;
    EasyLoading.show(status: 'Please wait...');
    EntertainProvider().getAttachment(transID).then((Response response) {
      try {
        if (response.statusCode == 200) {
          var responseBody = Map<String, dynamic>.from(response.body);
          var data =
              List<Map<String, dynamic>>.from(responseBody['data'] ?? []);
          attachmentList.assignAll(data);
        }
      } catch (e, stackTrace) {
        print('Error: $e');
        print('Stack trace: $stackTrace');
      } finally {
        isLoading.value = false; // Set isLoading to false after loading data
        EasyLoading.dismiss();
      }
    });
  }

  void getSingleData(String transID) {
    EntertainProvider().getSingleData(transID).then((Response response) {
      try {
        if (response.statusCode == 200) {
          var responseBody = response.body;
          var data = responseBody['data'];
          transData.value = data;
          // print(transData.value);
        } else {
          throw Exception('Failed to load entertain data');
        }
      } catch (e) {
        print('Error: $e');
      }
    });
  }

  void getPreviousData(String transID) {
    EntertainProvider().getSingleData(transID).then((Response response) {
      try {
        if (response.statusCode == 200) {
          var responseBody = response.body;
          var data = responseBody['data'];
          transPrevious.value = data;
          // print(transData.value);
        } else {
          throw Exception('Failed to load entertain data');
        }
      } catch (e) {
        print('Error: $e');
      }
    });
  }

  void approval(String transID, String action) async {
    String tokenFcm = "";
    String orderID = transID;
    String approvalStatus = action;
    String approvalNotes = notes.text;
    String deviceUser;
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      deviceUser = "${androidInfo.brand} ${androidInfo.device}";
    } else {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      deviceUser = iosInfo.utsname.machine;
    }
    String userID = SpUtil.getString("user_id")!;
    if (approvalStatus == 'REJECT' && approvalNotes.isEmpty) {
      Get.snackbar("Error", "Please add notes for this rejection",
          backgroundColor: Colors.red, colorText: Colors.white);
    } else {
      var data = {
        "order_id": orderID,
        "user_id": userID,
        "approval_status": approvalStatus,
        "approval_notes": approvalNotes.isEmpty ? 'OK' : approvalNotes,
        "device_info": deviceUser
      };
      print(data);
      try {
        EasyLoading.show(status: 'Please wait...');
        var response = await EntertainProvider().approval(data);
        if (response.body != null) {
          var responseBody = response.body;
          print(responseBody);
          var message = responseBody['message'];
          if (response.statusCode == 200) {
            Get.dialog(
              AlertDialog(
                title: const Text('Data successfully updated'),
                actions: [
                  TextButton(
                    onPressed: () {
                      // navigate to other page
                      Get.offAllNamed(Routes.HOME);
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          } else {
            Get.snackbar("Failed", message,
                backgroundColor: Colors.red, colorText: Colors.white);
          }
        } else {
          Get.dialog(
            AlertDialog(
              title: const Text('Data successfully updated'),
              actions: [
                TextButton(
                  onPressed: () {
                    // navigate to other page
                    Get.offAllNamed(Routes.HOME);
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      } catch (error) {
        print(error);
      } finally {
        EasyLoading.dismiss();
      }
    }
  }

  void openedPdf(String transID) async {
    String orderID = transID;
    String userID = SpUtil.getString("user_id")!;
    var data = {"order_id": orderID, "user_id": userID};
    try {
      EasyLoading.show(status: 'Please wait...');
      var response = await EntertainProvider().openedPdf(data);
      if (response.body != null) {
        var responseBody = response.body;
        print(responseBody);
        var message = responseBody['message'];
        if (response.statusCode == 200) {
          print("pdf updated to opened");
        } else {
          Get.snackbar("Failed", message,
              backgroundColor: Colors.red, colorText: Colors.white);
        }
      } else {
        print("response is null");
      }
    } catch (error) {
      print(error);
    } finally {
      EasyLoading.dismiss();
    }
  }

  void fetchSubsidiaries() async {
    try {
      final response = await LoginProvider().getSubsidiaries();
      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");
      if (response.statusCode == 200) {
        final List<Map<String, dynamic>> data =
            List<Map<String, dynamic>>.from(response.body['data']);
        subsidiaries.assignAll(data);
      } else {
        Get.snackbar('Error',
            'Failed to fetch subsidiaries data. Status: ${response.statusCode}',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      print("Response body: ${e.toString()}");
      Get.snackbar('Error',
          'An error occurred while fetching subsidiaries data: ${e.toString()}',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }
}
