import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:phintraco_apps/app/modules/attainment/views/confirm/confirmation_process_view.dart';
import 'package:phintraco_apps/app/modules/attainment/views/confirm/history_confirmation_view.dart';
import 'package:sp_util/sp_util.dart';

class NewConfirmationView extends StatefulWidget {
  final String attainmentId;

  const NewConfirmationView({Key? key, required this.attainmentId})
      : super(key: key);

  @override
  _NewConfirmationViewState createState() => _NewConfirmationViewState();
}

class _NewConfirmationViewState extends State<NewConfirmationView> {
  late Future<List<User>> _usersFuture;
  final _messageController = TextEditingController();
  String? _selectedUserId;

  @override
  void initState() {
    super.initState();
    _usersFuture = _fetchUsers();
  }

  Future<List<User>> _fetchUsers() async {
    final response = await http.get(Uri.parse(
        'https://approval.phintraco.com/api/attainment/listUserConfirm?order_id=${widget.attainmentId}'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success']) {
        List<User> users =
            (data['data'] as List).map((user) => User.fromJson(user)).toList();
        return users;
      } else {
        throw Exception('Failed to load users');
      }
    } else {
      throw Exception('Failed to load users');
    }
  }

  Future<void> _submitForm() async {
    if (_selectedUserId == null || _messageController.text.isEmpty) {
      Fluttertoast.showToast(msg: "Please fill all fields");
      return;
    }

    final response = await http.post(
      Uri.parse(
          'https://approval.phintraco.com/api/attainment/sendMessageConfirm'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'mode': 'new',
        'user_id': SpUtil.getString("user_id"),
        'order_id': widget.attainmentId,
        'send_message': _messageController.text,
        'send_to_user': _selectedUserId,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success']) {
        Fluttertoast.showToast(msg: "Message sent successfully");
        Get.off(() => ConfirmationProcessView(
            attainmentId: widget.attainmentId)); // Close the view on success
      } else {
        Fluttertoast.showToast(msg: "Failed to send message");
      }
    } else {
      Fluttertoast.showToast(msg: "Failed to send message");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Confirmation'),
        backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Get.to(() =>
                  HistoryConfirmationView(attainmentId: widget.attainmentId));
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            FutureBuilder<List<User>>(
              future: _usersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No users found');
                }

                final users = snapshot.data!;
                return DropdownButtonFormField<String>(
                  value: _selectedUserId,
                  hint: const Text('Select User'),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedUserId = newValue;
                    });
                  },
                  items: users.map((user) {
                    return DropdownMenuItem<String>(
                      value: user.userId,
                      child: Text(user.fullname),
                    );
                  }).toList(),
                  decoration: InputDecoration(
                    labelText: 'User',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  labelText: 'Message',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                maxLines: null, // Allows for expanding text area
                keyboardType: TextInputType.multiline,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitForm,
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all<Color>(
                      const Color.fromRGBO(12, 23, 79, 1)),
                  padding: MaterialStateProperty.all<EdgeInsets>(
                      const EdgeInsets.symmetric(vertical: 14)),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.0),
                    ),
                  ),
                ),
                child: const Text('Submit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class User {
  final String userId;
  final String fullname;

  User({required this.userId, required this.fullname});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'],
      fullname: json['fullname'],
    );
  }
}
