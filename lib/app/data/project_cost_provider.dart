import 'package:get/get.dart';
import 'package:phintraco_apps/app/data/base_provider.dart';
import 'package:sp_util/sp_util.dart';

class ProjectCostProvider extends BaseProvider {
  Future<Response> getData(int page, int perPage, String search,
      List<int> subsidiaries, String? startRange, String? endRange) {
    final Map<String, String> queryParams = {
      'page': '$page',
      'per_page': '$perPage',
      'user': SpUtil.getString("user_id")!,
    };

    if (subsidiaries.isNotEmpty) {
      queryParams['subsidiary'] = subsidiaries.join(',');
    }
    if (search.isNotEmpty) {
      queryParams['trx_number'] = search;
    }
    if (startRange != null && startRange.isNotEmpty) {
      queryParams['start_range'] = startRange;
    }
    if (endRange != null && endRange.isNotEmpty) {
      queryParams['end_range'] = endRange;
    }

    final queryString = Uri(queryParameters: queryParams).query;
    final url = '$myHttpServer/project_cost/list?$queryString';

    return get(url, headers: myHttpHeader);
  }

  Future<Response> getSystemNotes(String budgetCostId) {
    return get('$myHttpServer/project_cost/system_notes?id=$budgetCostId',
        headers: myHttpHeader);
  }

  Future<Response> getSingleData(String budgetCostId) {
    return get(
        '$myHttpServer/project_cost/detail?id=$budgetCostId&user_id=${SpUtil.getString("user_id")}',
        headers: myHttpHeader);
  }

  Future<Response> approval(var data) {
    return post('$myHttpServer/project_cost/approval', data,
        headers: myHttpHeader);
  }

  Future<Response> openedPdf(var data) {
    return post('$myHttpServer/project_cost/open_pdf', data,
        headers: myHttpHeader);
  }

  Future<Response> getHistoryChat({required String orderId}) async {
    final response = await get(
      '$myHttpServer/budget_cost/historyChat?order_id=$orderId',
    );
    return response;
  }
}
