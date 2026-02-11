import 'dart:convert';


class FetchFormsRespocne {
  bool? success;
  int? count;
  List<Data>? data;

  FetchFormsRespocne({this.success, this.count, this.data});

  factory FetchFormsRespocne.fromJson(Map<String, dynamic> json) {
    return FetchFormsRespocne(
      success: json['success'],
      count: json['count'],
      data: json['data'] != null
          ? List<Data>.from(
        json['data'].map((x) => Data.fromJson(x)),
      )
          : [],
    );
  }
}

class Data {
  String? id;
  int? entryId;
  int? formId;
  int? categoryId;
  int? caseStructId;
  int? caseId;
  String? caseTempId;
  Map<String, dynamic>? formJson; // ✅ Handles BOTH cases
  String? appVersion;
  String? formVersion;
  String? deviceId;
  String? mmuUnitId;
  String? recordUniqueId;
  int? remoteRecord;
  int? addedBy;
  String? addedOn;
  int? isSynced;
  dynamic remoteFormId;
  int? status;
  int? isactive;
  String? clientId;
  String? clientKey;
  String? createdDt;
  String? createdAt;
  String? updatedAt;
  int? v;
  String? recordCaseUniqueId;
  String? createdBy;

  Data({
    this.id,
    this.entryId,
    this.formId,
    this.categoryId,
    this.caseStructId,
    this.caseId,
    this.caseTempId,
    this.formJson,
    this.appVersion,
    this.formVersion,
    this.deviceId,
    this.mmuUnitId,
    this.recordUniqueId,
    this.remoteRecord,
    this.addedBy,
    this.addedOn,
    this.isSynced,
    this.remoteFormId,
    this.status,
    this.isactive,
    this.clientId,
    this.clientKey,
    this.createdDt,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.recordCaseUniqueId,
    this.createdBy,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['_id'],
      entryId: json['entry_id'],
      formId: json['form_id'],
      categoryId: json['category_id'],
      caseStructId: json['case_struct_id'],
      caseId: json['case_id'],
      caseTempId: json['case_temp_id'],

      /// 🔥 MAGIC PART — HANDLES STRING + MAP
      formJson: json['form_json'] is String
          ? jsonDecode(json['form_json'])
          : json['form_json'],

      appVersion: json['app_version'],
      formVersion: json['form_version'],
      deviceId: json['device_id'],
      mmuUnitId: json['mmu_unit_id'],
      recordUniqueId: json['record_unique_id'],
      remoteRecord: json['remote_record'],
      addedBy: json['added_by'],
      addedOn: json['added_on'],
      isSynced: json['is_synced'],
      remoteFormId: json['remote_form_id'],
      status: json['status'],
      isactive: json['isactive'],
      clientId: json['client_id'],
      clientKey: json['client_key'],
      createdDt: json['created_dt'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      v: json['__v'],
      recordCaseUniqueId: json['record_case_unique_id'],
      createdBy: json['created_by'],
    );
  }
}
