import 'authorization_stage_entity.dart';

class AuthorizationCapabilitiesEntity {
  final String scholarshipId;
  final String responsiblePersonId;
  final List<AuthorizationStageEntity> stages;

  const AuthorizationCapabilitiesEntity({
    required this.scholarshipId,
    required this.responsiblePersonId,
    this.stages = const [],
  });

  factory AuthorizationCapabilitiesEntity.fromJson(Map<String, dynamic> json) =>
      AuthorizationCapabilitiesEntity(
        scholarshipId: json['scholarshipId'] as String? ?? '',
        responsiblePersonId: json['responsiblePersonId'] as String? ?? '',
        stages: (json['stages'] as List?)
                ?.map((e) => AuthorizationStageEntity.fromJson(
                    Map<String, dynamic>.from(e as Map)))
                .toList() ??
            [],
      );

  AuthorizationStageEntity? stageFor(
    int? completedStep,
    DateTime? registrationCompletedOnUtc,
  ) {
    final targetStage = (completedStep != null && completedStep >= 4) ||
            registrationCompletedOnUtc != null
        ? 3
        : 2;
    try {
      return stages.firstWhere((s) => s.stage == targetStage);
    } catch (_) {
      return null;
    }
  }

  AuthorizationStageEntity? get resendStage {
    final candidates =
        stages.where((s) => s.stage == 4 || s.stage == 5).toList();
    if (candidates.isEmpty) return null;

    final open = candidates.where((s) => s.canPerform).toList();
    final pool = open.isNotEmpty ? open : candidates;

    pool.sort((a, b) {
      final da = a.effectiveDeadline;
      final db = b.effectiveDeadline;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
    return pool.first;
  }
}
