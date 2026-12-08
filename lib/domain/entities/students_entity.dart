class StudentsEntity {
  final String id;
  final String name;
  final int? status;

  const StudentsEntity({
    required this.id,
    required this.name,
    this.status,
  });

  factory StudentsEntity.fromJson(Map<String, dynamic> json) {
    final id = json['id'] ?? json['studentId'];
    final name =
        json['name'] ?? json['studentName'] ?? json['familyMemberName'];
    final status = json['status'] ?? json['registrationStatus'];
    return StudentsEntity(
      id: id?.toString() ?? '',
      name: name?.toString() ?? '',
      status: status is int ? status : int.tryParse(status?.toString() ?? ''),
    );
  }
}
