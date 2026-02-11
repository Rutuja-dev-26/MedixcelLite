import 'dart:convert';

class GetForm {
  final String formId;
  final Map<String, dynamic> json;
  final String name;
  final int clientId;
  final int formVersion;
  final List<dynamic> disabled;

  GetForm({
    required this.formId,
    required this.json,
    required this.name,
    required this.clientId,
    required this.formVersion,
    required this.disabled,
  });

  factory GetForm.fromJson(Map<String, dynamic> json) {
    try {
      return GetForm(
        formId: json['form_id']?.toString() ?? '',
        json: json['json'] != null ? jsonDecode(json['json']) : {},
        name: json['name']?.toString() ?? '',
        clientId: int.tryParse(json['client_id']?.toString() ?? '0') ?? 0,
        formVersion: int.tryParse(json['form_version']?.toString() ?? '0') ?? 0,
        disabled: json['disabled'] is List ? json['disabled'] : [],
      );
    } catch (e) {
      print("❌ Error in GetForm.fromJson: $e");
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'form_id': formId,
      'json': jsonEncode(json),
      'name': name,
      'client_id': clientId,
      'form_version': formVersion,
      'disabled': disabled,
    };
  }
}

