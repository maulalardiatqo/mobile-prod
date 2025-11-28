import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:phintraco_apps/app/modules/attainment/views/attainment_detail_view.dart';
import 'package:phintraco_apps/app/modules/attainment/views/confirm/end_confirmation_view.dart';
import 'package:phintraco_apps/app/modules/attainment/views/confirm/history_confirmation_view.dart';
import 'package:sp_util/sp_util.dart';

class ConfirmationProcessView extends StatefulWidget {
  final String attainmentId;

  const ConfirmationProcessView({Key? key, required this.attainmentId})
      : super(key: key);

  @override
  _ConfirmationProcessViewState createState() =>
      _ConfirmationProcessViewState();
}

class _ConfirmationProcessViewState extends State<ConfirmationProcessView> {
  final TextEditingController _messageController = TextEditingController();
  late Future<Map<String, dynamic>> _chatMessagesFuture;
  String? sessionCode;
  String? fromUserId;

  @override
  void initState() {
    super.initState();
    _chatMessagesFuture = _fetchChatData();
  }

  Future<Map<String, dynamic>> _fetchChatData() async {
    final response = await http.get(
      Uri.parse(
          'https://approval.phintraco.com/api/attainment/chatActive?order_id=${widget.attainmentId}'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final chatData = data['data'];
      final titleChat = chatData['title_chat'] as String;
      final listChat = chatData['list_chat'] as List<dynamic>;

      if (listChat.isNotEmpty) {
        sessionCode = listChat[0]['session_code'];
        fromUserId = listChat[0]['from_user_id'];
      }

      return {
        'title_chat': titleChat,
        'list_chat': listChat,
      };
    } else {
      throw Exception('Failed to fetch chat data');
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || sessionCode == null) return;

    try {
      final response = await http.post(
        Uri.parse(
            'https://approval.phintraco.com/api/attainment/sendMessageConfirm'),
        headers: {
          'Authorization': 'Bearer ${SpUtil.getString("token")!}',
        },
        body: json.encode({
          'mode': 'continue',
          'user_id': SpUtil.getString("user_id") ?? '',
          'session_code': sessionCode!,
          'send_message': _messageController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _chatMessagesFuture = _fetchChatData();
          });
        }
        _messageController.clear();
        Fluttertoast.showToast(msg: "Message sent successfully");
      } else {
        _showErrorAlert('Failed to send message');
      }
    } catch (e) {
      _showErrorAlert('An error occurred: $e');
    }
  }

  Future<void> _endConfirmation() async {
    if (fromUserId != SpUtil.getString("user_id")) return;

    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('End Confirmation'),
          content: const Text('Are you sure you want to end the confirmation?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close the dialog
                try {
                  final response = await http.post(
                    Uri.parse(
                        'https://approval.phintraco.com/api/attainment/endConfirm'),
                    headers: {
                      'Authorization': 'Bearer ${SpUtil.getString("token")!}',
                    },
                    body: json.encode({
                      'user_id': SpUtil.getString("user_id"),
                      'session_code': sessionCode ?? '',
                    }),
                  );

                  if (response.statusCode == 200) {
                    Fluttertoast.showToast(
                        msg: "Confirmation ended successfully");
                    // Use Get.off to replace the current screen
                    Get.off(() =>
                        EndConfirmationView(attainmentId: widget.attainmentId));
                  } else {
                    _showErrorAlert('Failed to end confirmation');
                  }
                } catch (e) {
                  _showErrorAlert('An error occurred: $e');
                }
              },
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorAlert(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Get.to(() => AttainmentDetailPage(attainmentId: widget.attainmentId));
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Confirmation Process'),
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
        body: FutureBuilder<Map<String, dynamic>>(
          future: _chatMessagesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No messages available'));
            }

            final titleChat = snapshot.data!['title_chat'] as String;
            final chatMessages = snapshot.data!['list_chat'] as List<dynamic>;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    titleChat,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        ListView.builder(
                          itemCount: chatMessages.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final message = chatMessages[index];
                            final isCurrentUser = message['from_user_id'] ==
                                SpUtil.getString("user_id");
                            return ListTile(
                              title: Align(
                                alignment: isCurrentUser
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isCurrentUser
                                        ? Colors.blue[100]
                                        : Colors.grey[300],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: isCurrentUser
                                        ? CrossAxisAlignment.end
                                        : CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        message['confirmation_message'] ?? '',
                                        style: const TextStyle(
                                            color: Colors.black),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        message['created_at'] ?? '',
                                        style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              subtitle: Align(
                                alignment: isCurrentUser
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Text(
                                  message['from_username'] ?? '',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Type your message...',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                          filled: true,
                          fillColor: Colors.grey[200],
                        ),
                        maxLines: null,
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _sendMessage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color.fromRGBO(12, 23, 79, 1),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Send'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (fromUserId == SpUtil.getString("user_id"))
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _endConfirmation,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('End Confirmation'),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        resizeToAvoidBottomInset: true, // Adjust when keyboard is open
      ),
    );
  }
}
