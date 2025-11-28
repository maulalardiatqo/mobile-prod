import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintraco_apps/app/data/attainment_provider.dart';
import 'package:sp_util/sp_util.dart';

class HistoryConfirmationView extends StatelessWidget {
  final String attainmentId;
  const HistoryConfirmationView({Key? key, required this.attainmentId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String currentUserId = SpUtil.getString("user_id") ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('History Confirmation'),
        backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder(
        future: fetchHistoryData(attainmentId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
            return const Center(child: Text('No history available.'));
          }

          final historyData = snapshot.data as List;

          return ListView.builder(
            itemCount: historyData.length,
            itemBuilder: (context, index) {
              final session = historyData[index];
              final title = session['title_chat'];
              final chats = session['list_chat'];

              return Card(
                margin: const EdgeInsets.all(8.0),
                elevation: 2,
                child: ExpansionTile(
                  title: Text(title),
                  children: chats.map<Widget>((chat) {
                    bool isCurrentUser = chat['from_user_id'] == currentUserId;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 4.0, horizontal: 8.0),
                      child: Align(
                        alignment: isCurrentUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: isCurrentUser
                                ? Colors.blue[100]
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Column(
                            crossAxisAlignment: isCurrentUser
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Text(
                                'From: ${chat['from_username']} | On: ${chat['created_at']}',
                                style: TextStyle(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.bold,
                                  color: isCurrentUser
                                      ? Colors.black
                                      : Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                chat['confirmation_message']!,
                                style: const TextStyle(fontSize: 16.0),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<List> fetchHistoryData(String attainmentId) async {
    // Replace with actual API call
    final response =
        await AttainmentProvider().getHistoryChat(orderId: attainmentId);
    if (response.statusCode == 200) {
      final responseBody = response.body;
      return responseBody['data'];
    } else {
      throw Exception('Failed to load history');
    }
  }
}
