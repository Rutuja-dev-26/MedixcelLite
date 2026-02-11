class PatientVisit {
  final String name;
  final String id;
  final String gender;
  final String regDate;
  final String iconPath; // for synced/unsynced icons

  PatientVisit({
    required this.name,
    required this.id,
    required this.gender,
    required this.regDate,
    required this.iconPath,
  });
}
