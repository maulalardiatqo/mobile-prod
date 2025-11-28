import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:phintraco_apps/app/modules/attainment/views/attainment_view.dart';
import 'dart:convert';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:phintraco_apps/app/modules/attainment/views/attainment_detail_view.dart';
import 'package:sp_util/sp_util.dart';

class ListConfirmationView extends StatefulWidget {
  const ListConfirmationView({Key? key}) : super(key: key);

  @override
  _ListConfirmationViewState createState() => _ListConfirmationViewState();
}

class _ListConfirmationViewState extends State<ListConfirmationView> {
  late int _currentPage;
  final int _perPage = 10;
  late String _userId;
  List<ConfirmationItem> _confirmations = [];
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  @override
  void initState() {
    super.initState();
    _currentPage = 1;
    _userId = SpUtil.getString('user_id') ?? ''; // Get the user ID from SpUtil
    _fetchConfirmations(initial: true);
  }

  Future<void> _fetchConfirmations({bool initial = false}) async {
    if (initial) {
      _currentPage = 1;
    } else {
      _currentPage++;
    }

    final response = await http.get(Uri.parse(
        'https://approval.phintraco.com/api/attainment/list_confirmation?page=$_currentPage&per_page=$_perPage&user=$_userId'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success']) {
        final newData = (data['data'] as List)
            .map((item) => ConfirmationItem.fromJson(item))
            .toList();
        setState(() {
          if (initial) {
            _confirmations = newData;
            _refreshController.refreshCompleted();
          } else {
            _confirmations.addAll(newData);
            _refreshController.loadComplete();
          }
        });
      } else {
        _refreshController.loadFailed();
        throw Exception('Failed to load confirmations');
      }
    } else {
      _refreshController.loadFailed();
      throw Exception('Failed to load confirmations');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Get.to(() => const AttainmentView());
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('List Confirmation'),
          backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
          foregroundColor: Colors.white,
        ),
        body: SmartRefresher(
          controller: _refreshController,
          enablePullUp: true,
          onRefresh: () => _fetchConfirmations(initial: true),
          onLoading: _fetchConfirmations,
          child: ListView.separated(
            itemCount: _confirmations.length,
            itemBuilder: (BuildContext context, int index) {
              var item = _confirmations[index];
              String revisionAf = item.af_revision ?? '-';
              return ListTile(
                title: Text(item.af_no_af),
                subtitle:
                    Text("AF Name : ${item.af_name} | Revision : $revisionAf"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.new_chat_confirmation == 'T')
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: Colors.red, // Background color of the label
                          borderRadius:
                              BorderRadius.circular(12.0), // Rounded corners
                        ),
                        child: const Text(
                          'New Message',
                          style: TextStyle(
                            color: Colors.white, // Text color
                            fontSize: 12.0, // Font size
                          ),
                        ),
                      ),
                    const SizedBox(
                        width: 8.0), // Spacing between label and arrow
                    const Icon(Icons.arrow_forward_ios),
                  ],
                ),
                onTap: () {
                  Get.to(
                      () => AttainmentDetailPage(attainmentId: item.af_head_id),
                      transition: Transition.rightToLeft);
                },
              );
            },
            separatorBuilder: (BuildContext context, int index) {
              return const Divider();
            },
          ),
        ),
      ),
    );
  }
}

class ConfirmationItem {
  final String af_revision;
  final String af_no_af;
  final String af_name;
  final String af_head_id;
  final String new_chat_confirmation;

  ConfirmationItem({
    required this.af_revision,
    required this.af_no_af,
    required this.af_name,
    required this.af_head_id,
    required this.new_chat_confirmation,
  });

  factory ConfirmationItem.fromJson(Map<String, dynamic> json) {
    return ConfirmationItem(
      af_revision: json['af_revision'] ?? '-',
      af_no_af: json['af_no_af'] ?? '-',
      af_name: json['af_name'] ?? '-',
      af_head_id: json['af_head_id'] ?? '-',
      new_chat_confirmation: json['new_chat_confirmation'] ?? 'F',
    );
  }
}
