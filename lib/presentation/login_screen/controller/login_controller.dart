import 'package:dio/dio.dart';

import '../../../networking/dio_client.dart';

class LoginController extends DioClient {
  Future<Response?> loginApp(Map<String, dynamic> formData) async {
    return await requestPOST(
      path: "/authinticateUserLite.php",
      body: FormData.fromMap(formData),
      contentType: Headers.formUrlEncodedContentType,
    );
  }

  Future<Response?> getForms(String appKey) async {
    return await requestGET(
      path: "/getFroms.php",
      queryParameters: {"appkey": appKey},
      options: Options(
        responseType: ResponseType.json,
        headers: {
          "Cookie": "PHPSESSID=ifbnqkps43q22dttnd8odoh6r7a8i8sgqti9gvvkt6os8mea",
        },
      ),
    );
  }

  Future<Response?> storeAllFormsData(Map<String, dynamic> body) async {
    return await requestPOST(
      path: "/storeAllCaseData.php",
      body: body,
    );
  }

  Future<Response?> appLog(Map<String, dynamic> body) async {
    return await requestPOST(
      path: "/getAllRemoteCaseData.php",
      body: body,
    );
  }
  Future<Response?> fetchForms(Map<String, dynamic> body) async {
    return await requestPOSTMongo(
      path: "form-entries/filter",
      body: body,
    );

  }
}
