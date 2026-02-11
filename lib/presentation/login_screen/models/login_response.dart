/// code : "000"
/// message : "Login success"
/// user_id : "243"
/// data : ["243","4","deep4you","Deepak","Plus@911","deep4you","2","59","3","5","0","0","0","","","",""]
/// staff_info : {"staff_name":"Deepak  Kumar","doctor_reg_no":"REG-123434","doctor_degree":"MBBS"}

class LoginResponse {
  LoginResponse({
      String? code, 
      String? message, 
      String? userId, 
      List<String>? data, 
      StaffInfo? staffInfo,}){
    _code = code;
    _message = message;
    _userId = userId;
    _data = data;
    _staffInfo = staffInfo;
}

  LoginResponse.fromJson(dynamic json) {
    _code = json['code'];
    _message = json['message'];
    _userId = json['user_id'];
    _data = json['data'] != null ? json['data'].cast<String>() : [];
    _staffInfo = json['staff_info'] != null ? StaffInfo.fromJson(json['staff_info']) : null;
  }
  String? _code;
  String? _message;
  String? _userId;
  List<String>? _data;
  StaffInfo? _staffInfo;
LoginResponse copyWith({  String? code,
  String? message,
  String? userId,
  List<String>? data,
  StaffInfo? staffInfo,
}) => LoginResponse(  code: code ?? _code,
  message: message ?? _message,
  userId: userId ?? _userId,
  data: data ?? _data,
  staffInfo: staffInfo ?? _staffInfo,
);
  String? get code => _code;
  String? get message => _message;
  String? get userId => _userId;
  List<String>? get data => _data;
  StaffInfo? get staffInfo => _staffInfo;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['code'] = _code;
    map['message'] = _message;
    map['user_id'] = _userId;
    map['data'] = _data;
    if (_staffInfo != null) {
      map['staff_info'] = _staffInfo?.toJson();
    }
    return map;
  }

}

/// staff_name : "Deepak  Kumar"
/// doctor_reg_no : "REG-123434"
/// doctor_degree : "MBBS"

class StaffInfo {
  StaffInfo({
      String? staffName, 
      String? doctorRegNo, 
      String? doctorDegree,}){
    _staffName = staffName;
    _doctorRegNo = doctorRegNo;
    _doctorDegree = doctorDegree;
}

  StaffInfo.fromJson(dynamic json) {
    _staffName = json['staff_name'];
    _doctorRegNo = json['doctor_reg_no'];
    _doctorDegree = json['doctor_degree'];
  }
  String? _staffName;
  String? _doctorRegNo;
  String? _doctorDegree;
StaffInfo copyWith({  String? staffName,
  String? doctorRegNo,
  String? doctorDegree,
}) => StaffInfo(  staffName: staffName ?? _staffName,
  doctorRegNo: doctorRegNo ?? _doctorRegNo,
  doctorDegree: doctorDegree ?? _doctorDegree,
);
  String? get staffName => _staffName;
  String? get doctorRegNo => _doctorRegNo;
  String? get doctorDegree => _doctorDegree;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['staff_name'] = _staffName;
    map['doctor_reg_no'] = _doctorRegNo;
    map['doctor_degree'] = _doctorDegree;
    return map;
  }

}