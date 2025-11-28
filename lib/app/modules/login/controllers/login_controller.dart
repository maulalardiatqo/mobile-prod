import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:phintraco_apps/app/data/login_provider.dart';
import 'package:phintraco_apps/app/routes/app_pages.dart';
import 'package:sp_util/sp_util.dart';

class LoginController extends GetxController {
  TextEditingController txtEmail = TextEditingController();
  TextEditingController txtPassword = TextEditingController();
  RxBool obscureText = true.obs;

  void togglePasswordVisibility() {
    obscureText.toggle();
  }

  void auth() async {
    String tokenFcm = "";
    await FirebaseMessaging.instance.getToken().then((value) {
      tokenFcm = value!;
    });

    String email = txtEmail.text;
    String password = txtPassword.text;

    // Check if email or password is empty
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Email dan Password tidak boleh kosong",
          backgroundColor: Colors.red, colorText: Colors.white);
    } else {
      EasyLoading.show(status: 'Please wait...');
      var data = {"email": email, "password": password, "fcm_token": tokenFcm};

      // Call the Login API
      LoginProvider().auth(data).then((value) async {
        var responseBody = value.body;
        var message = responseBody['message'];

        // Check if login is successful
        if (value.statusCode == 200) {
          var data = responseBody['data'];
          var userId = data['user_id'].toString();
          var token = data['token'];
          var fullname = data['nama'];
          var sessionId = data['session_id'];

          // Save user data to shared preferences
          SpUtil.putString('user_id', userId);
          SpUtil.putString('token', token);
          SpUtil.putString('session_id', sessionId);
          SpUtil.putString('fullname', fullname);
          SpUtil.putBool('isLogin', true);

          // Access data
          List access = data['access'];

          // Convert the access data to JSON and save it
          String accessJson = jsonEncode(access);

          // Use await to save access data to SpUtil
          await SpUtil.putString('access', accessJson);

          // Navigate to the Home screen
          Get.offAllNamed(Routes.HOME);
        } else {
          // If login fails, show the error message
          Get.snackbar("Failed", message,
              backgroundColor: Colors.red, colorText: Colors.white);
        }

        // Dismiss loading indicator
        EasyLoading.dismiss();
      });
    }
  }
}
