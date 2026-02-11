/// code : "000"
/// message : "None Case Data is Fetched."
/// count : 0
/// data : null

class AppLog {
  AppLog({
      String? code, 
      String? message, 
      num? count, 
      dynamic data,}){
    _code = code;
    _message = message;
    _count = count;
    _data = data;
}

  AppLog.fromJson(dynamic json) {
    _code = json['code'];
    _message = json['message'];
    _count = json['count'];
    _data = json['data'];
  }
  String? _code;
  String? _message;
  num? _count;
  dynamic _data;
AppLog copyWith({  String? code,
  String? message,
  num? count,
  dynamic data,
}) => AppLog(  code: code ?? _code,
  message: message ?? _message,
  count: count ?? _count,
  data: data ?? _data,
);
  String? get code => _code;
  String? get message => _message;
  num? get count => _count;
  dynamic get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    map['message'] = _message;
    map['count'] = _count;
    map['data'] = _data;
    return map;
  }

}