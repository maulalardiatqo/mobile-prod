import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: Colors.black,
        ),
        backgroundColor: Colors.white,
        body: Container(
          padding: EdgeInsets.all(25),
          child: Column(
            children: [
              Text(
                "Phintraco Approval, ",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30),
              ),
              SizedBox(height: 10),
              Text(
                "Silahkan masukan email & password akun anda.",
                style: TextStyle(color: Colors.black54),
              ),
              SizedBox(height: 30),
              TextField(
                controller: controller.txtEmail,
                decoration: InputDecoration(
                  labelText: "Email",
                ),
              ),
              SizedBox(height: 20),
              Obx(() => TextField(
                    controller: controller.txtPassword,
                    obscureText: controller.obscureText.value,
                    decoration: InputDecoration(
                      labelText: "Password",
                      suffixIcon: IconButton(
                        onPressed: controller.togglePasswordVisibility,
                        icon: Icon(
                          controller.obscureText.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                    ),
                  )),
              SizedBox(height: 50),
              ElevatedButton(
                  onPressed: () => controller.auth(),
                  child: Text(
                    "LOGIN",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 7, 14, 142),
                    fixedSize: Size(Get.width, 50),
                  ))
            ],
          ),
        ));
  }
}
