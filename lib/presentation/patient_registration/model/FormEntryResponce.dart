/// success : true
/// message : "Form entry saved successfully"
/// mongoId : "6982f5144574d6c405832628"
/// record_unique_id : "MU-H01-3726288954"

class FormEntryResponce {
  FormEntryResponce({
      bool? success, 
      String? message, 
      String? mongoId, 
      String? recordUniqueId,}){
    _success = success;
    _message = message;
    _mongoId = mongoId;
    _recordUniqueId = recordUniqueId;
}

  FormEntryResponce.fromJson(dynamic json) {
    _success = json['success'];
    _message = json['message'];
    _mongoId = json['mongoId'];
    _recordUniqueId = json['record_unique_id'];
  }
  bool? _success;
  String? _message;
  String? _mongoId;
  String? _recordUniqueId;
FormEntryResponce copyWith({  bool? success,
  String? message,
  String? mongoId,
  String? recordUniqueId,
}) => FormEntryResponce(  success: success ?? _success,
  message: message ?? _message,
  mongoId: mongoId ?? _mongoId,
  recordUniqueId: recordUniqueId ?? _recordUniqueId,
);
  bool? get success => _success;
  String? get message => _message;
  String? get mongoId => _mongoId;
  String? get recordUniqueId => _recordUniqueId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = _success;
    map['message'] = _message;
    map['mongoId'] = _mongoId;
    map['record_unique_id'] = _recordUniqueId;
    return map;
  }

}