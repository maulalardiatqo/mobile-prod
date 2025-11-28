import 'package:get/get.dart';
import 'package:phintraco_apps/app/data/base_provider.dart';
import 'package:sp_util/sp_util.dart';

class LoginProvider extends BaseProvider {
  Future<Response> auth(var data) {
    var myHeader = {'Accept': 'application/json'};
    return post('$myHttpServer/auth/login', data, headers: myHeader);
  }

  Future<Response> getSubsidiaries() {
    var myHeader = {'Accept': 'application/json'};
    return get(
        '$myHttpServer/auth/subsidiary_user?user_id=${SpUtil.getString("user_id")!}',
        headers: myHeader);
  }
}
