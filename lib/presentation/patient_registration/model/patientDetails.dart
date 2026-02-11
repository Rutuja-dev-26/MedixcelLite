import 'dart:convert';

class Patient {
  final String recordId;
  final String name;
  final String gender;
  final String regDate;
  final String? dob;
  final String? address;
  final String? abhaId;
  final String? aadhaar;

  Patient({
    required this.recordId,
    required this.name,
    required this.gender,
    required this.regDate,
    this.dob,
    this.address,
    this.abhaId,
    this.aadhaar,
  });

  factory Patient.fromDb(Map<String, Object?> row) {
    final decoded = jsonDecode(row['form_json'] as String);

    final Map<String, dynamic> formJson =
    decoded is List ? (decoded.first as Map<String, dynamic>) : decoded;

    return Patient(
      recordId: row['record_unique_id'] as String,
      name:
      "${formJson['first_name'] ?? ''} ${formJson['last_name'] ?? ''}".trim(),
      gender: formJson['gender'] ?? "----",
      regDate: (row['created_dt'] as String).split("T").first,
      dob: formJson['date_of_birth'] ?? "----",
      address: formJson['address'] ?? "----",
      abhaId: formJson['aabha_id'] ?? "----",
      aadhaar: formJson['id_proof_value'] ?? "----", // Aadhaar number
    );
  }
}
