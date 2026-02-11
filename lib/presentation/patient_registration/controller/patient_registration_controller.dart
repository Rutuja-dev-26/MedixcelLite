import 'package:dio/dio.dart';

import '../../../networking/dio_client.dart';

class PatientRegistrationController extends DioClient {

  Future<Response?> addForms(Map<String, dynamic> body) async {
    return await requestPOSTMongo(
      path: "form-entry",
      body: body,
    );
  }

}
