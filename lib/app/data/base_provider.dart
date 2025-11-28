import 'package:get/get.dart';
import 'package:sp_util/sp_util.dart';

class BaseProvider extends GetConnect {
  var myHttpServer = "https://approval.phintraco.com/api";
  var myHttpHeader = {
    'Accept': 'application/json',
    'Authorization': 'Bearer ${SpUtil.getString("token")!}',
  };
}
