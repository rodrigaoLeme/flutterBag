class CancellationTypesEntity {
  final int id;
  final String? name;
  final bool? requiresObservation;

  const CancellationTypesEntity({
    required this.id,
    this.name,
    this.requiresObservation,
  });

  factory CancellationTypesEntity.fromJson(Map<String, dynamic> json) =>
      CancellationTypesEntity(
        id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
        name: json['name'] as String?,
        requiresObservation: json['requiresObservation'] as bool? ?? false,
      );
}
