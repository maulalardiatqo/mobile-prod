import 'package:get/get.dart';
import 'package:phintraco_apps/app/data/base_provider.dart';
import 'package:sp_util/sp_util.dart';

class HomeProviderProvider extends BaseProvider {
  Future<Response> logout(var data) {
    var myHeader = {'Accept': 'application/json'};
    return post('$myHttpServer/auth/logout', data, headers: myHeader);
  }

  Future<Response> checkSessionLogin() {
    return get(
        '$myHttpServer/auth/session_user?user_id=${SpUtil.getString("user_id")!}',
        headers: myHttpHeader);
  }

  Future<Response> getDataAf() {
    return get(
        '$myHttpServer/attainment/list?page=1&per_page=1000&user=${SpUtil.getString("user_id")!}',
        headers: myHttpHeader);
  }

  Future<Response> getDataBc() {
    return get(
        '$myHttpServer/budget_cost/list?page=1&per_page=1000&user=${SpUtil.getString("user_id")!}',
        headers: myHttpHeader);
  }

  Future<Response> getDataPc() {
    return get(
        '$myHttpServer/project_cost/list?page=1&per_page=1000&user=${SpUtil.getString("user_id")!}',
        headers: myHttpHeader);
  }

  Future<Response> getDataPb() {
    return get(
        '$myHttpServer/bill/list?page=1&per_page=1000&user=${SpUtil.getString("user_id")!}',
        headers: myHttpHeader);
  }

  Future<Response> getDataEn() {
    return get(
        '$myHttpServer/entertain/list?page=1&per_page=1000&user=${SpUtil.getString("user_id")!}',
        headers: myHttpHeader);
  }
}
