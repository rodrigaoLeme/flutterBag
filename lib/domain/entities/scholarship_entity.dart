import 'announcement_enums.dart';
import 'authorization_capabilities_entity.dart';
import 'authorization_stage_entity.dart';
import 'scholarship_process_period_entity.dart';
import 'students_entity.dart';

class ScholarshipEntity {
  final String id;
  final int academicYear;
  final int? currentStep;
  final int? completedStep;
  final DateTime? finishedOnUtc;
  final DateTime? canceledOnUtc;
  final DateTime? updatedOnUtc;
  final String? processPeriodId;
  final ProcessType? processType;
  final ApplicantScholarshipStatus? status;
  final List<StudentsEntity>? students;
  final ScholarshipStatus? scholarshipStatus;
  final DateTime createdOnUtc;
  final DateTime? registrationCompletedOnUtc;
  final int declassificationType;
  final String? administrativeAcronym;
  final String? announcementId;
  final String? announcementTitle;
  final EducationLevel? educationLevel;
  final ScholarshipType? scholarshipType;
  final int? registrationSequence;
  final String? timeZone;
  final ScholarshipProcessPeriodEntity? processPeriod;
  final AuthorizationCapabilitiesEntity? authorizationCapabilities;
  final int? pendingDocumentsCount;

  const ScholarshipEntity({
    required this.id,
    required this.academicYear,
    this.currentStep,
    this.completedStep,
    this.finishedOnUtc,
    this.canceledOnUtc,
    this.updatedOnUtc,
    this.processPeriodId,
    this.processType,
    this.status,
    this.students,
    this.scholarshipStatus,
    required this.createdOnUtc,
    this.registrationCompletedOnUtc,
    this.declassificationType = 0,
    this.administrativeAcronym,
    this.announcementId,
    this.announcementTitle,
    this.educationLevel,
    this.scholarshipType,
    this.registrationSequence,
    this.timeZone,
    this.processPeriod,
    this.authorizationCapabilities,
    this.pendingDocumentsCount,
  });

  static bool _hasDate(DateTime? date) => date != null && date.year > 1;

  // Inscrição somente leitura — não pode retomar
  bool get isReadOnly =>
      _hasDate(finishedOnUtc) ||
      completedStep == 6 ||
      _hasDate(canceledOnUtc) ||
      declassificationType != 0;

  // Stage relevante baseado no completedStep
  AuthorizationStageEntity? get relevantStage {
    if (status == ApplicantScholarshipStatus.pendingDocuments) {
      return authorizationCapabilities?.resendStage;
    }
    return authorizationCapabilities?.stageFor(
      completedStep,
      registrationCompletedOnUtc,
    );
  }

  // Data do banner — effectiveDeadline do stage relevante
  DateTime? get bannerDeadline => relevantStage?.effectiveDeadline;

  String? get effectiveProcessPeriodId =>
      (processPeriodId != null && processPeriodId!.isNotEmpty)
          ? processPeriodId
          : processPeriod?.id;

  bool get canContinue => !isReadOnly;

  // Rótulo do botão de continuar
  String get continueLabel => (completedStep != null && completedStep! >= 4)
      ? 'Enviar documentação'
      : 'Continuar inscrição';

  // Step para navegar ao retomar: currentStep == null ? 1 : currentStep + 1
  int get resumeStep => currentStep == null ? 1 : currentStep! + 1;

  bool get isFinished => finishedOnUtc != null;
  bool get isInProgress =>
      status == ApplicantScholarshipStatus.registrationInProgress;

  /// Status da home depois da inscrição: Conferência, Em Análise ou Concluído.
  ScholarshipStatus? get requestStatus {
    final fromDetail = _statusFromApplicant(status);
    final fromProcess = _statusFromScholarship(scholarshipStatus);
    final resolved = _laterStatus(fromDetail, fromProcess);
    if (resolved != null) return resolved;
    if (completedStep != null && completedStep! >= 6) {
      return ScholarshipStatus.reviewed;
    }
    return scholarshipStatus;
  }

  static ScholarshipStatus? _statusFromApplicant(
    ApplicantScholarshipStatus? status,
  ) {
    if (status == null || status.isDeclassified || status.isCanceled) {
      return null;
    }
    final value = status.value;
    if (value >= 270 && value <= 290) return ScholarshipStatus.closed;
    if (value >= 210 && value <= 260) return ScholarshipStatus.analysis;
    if (value == 120 || (value >= 150 && value <= 170)) {
      return ScholarshipStatus.reviewed;
    }
    return null;
  }

  static ScholarshipStatus? _statusFromScholarship(ScholarshipStatus? status) {
    if (status == ScholarshipStatus.reviewed ||
        status == ScholarshipStatus.analysis ||
        status == ScholarshipStatus.closed) {
      return status;
    }
    return null;
  }

  static ScholarshipStatus? _laterStatus(
    ScholarshipStatus? first,
    ScholarshipStatus? second,
  ) {
    if (first == null) return second;
    if (second == null) return first;
    return first.value >= second.value ? first : second;
  }
}
