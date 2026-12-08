import 'announcement_enums.dart';
import 'process_enums.dart';

class CandidateEntity {
  final String? id;
  final String? familyMemberId;
  final String? name;
  final String? cpf;
  final int? guardianRelationship;
  final String? schoolId;
  final String? schoolName;
  final String? gradeId;
  final String? gradeName;
  final int? educationLevel;
  final int? scholarshipType;
  final bool? highSchoolScholarshipHolder;
  final int? resultStatus;
  final int? registrationStatus;
  final String? processCode;
  final DateTime? enrollmentDeadline;
  final ConcessionTermStatus? concessionTerm;

  const CandidateEntity({
    this.id,
    this.familyMemberId,
    this.name,
    this.cpf,
    this.guardianRelationship,
    this.schoolId,
    this.schoolName,
    this.gradeId,
    this.gradeName,
    this.educationLevel,
    this.scholarshipType,
    this.highSchoolScholarshipHolder,
    this.resultStatus,
    this.registrationStatus,
    this.processCode,
    this.enrollmentDeadline,
    this.concessionTerm,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'familyMemberId': familyMemberId,
        'name': name,
        'cpf': cpf,
        'guardianRelationship': guardianRelationship,
        'schoolId': schoolId,
        'schoolName': schoolName,
        'gradeId': gradeId,
        'gradeName': gradeName,
        'educationLevel': educationLevel,
        'scholarshipType': scholarshipType,
        'highSchoolScholarshipHolder': highSchoolScholarshipHolder,
        'resultStatus': resultStatus,
        'registrationStatus': registrationStatus,
        'processCode': processCode,
        'enrollmentDeadline': enrollmentDeadline?.toIso8601String(),
        'concessionTerm': concessionTerm?.name,
      };

  Map<String, dynamic> toStudentRequestBody({int? educationLevel}) {
    final level = _effectiveEducationLevel(educationLevel);
    final type = _resolvedScholarshipType(level);
    final json = <String, dynamic>{
      'familyMemberId': familyMemberId,
      'schoolId': schoolId,
      'academicCourseId': gradeId,
      'legalPersonType': guardianRelationship,
      if (level != null) 'educationLevel': level,
      'scholarshipType': type,
      'completedGraduation': false,
      'currentlyEnrolledInGraduation': false,
      if (level == EducationLevel.higher.value)
        'highSchoolScholarshipHolder': highSchoolScholarshipHolder ?? false,
    };
    json.removeWhere((_, value) => value == null || value == '');
    return json;
  }

  int? _effectiveEducationLevel(int? formLevel) {
    final stored = educationLevel;
    if (stored == EducationLevel.higher.value ||
        stored == EducationLevel.basic.value) {
      return stored;
    }
    if (formLevel == EducationLevel.higher.value ||
        formLevel == EducationLevel.basic.value) {
      return formLevel;
    }
    return stored ?? formLevel;
  }

  int _resolvedScholarshipType(int? level) {
    if (level == EducationLevel.higher.value) {
      return ScholarshipType.cebas.value;
    }
    if (level == EducationLevel.basic.value) {
      return ScholarshipType.cebas.value;
    }
    if (scholarshipType == ScholarshipType.cebas.value ||
        scholarshipType == ScholarshipType.prouni.value) {
      return scholarshipType!;
    }
    return ScholarshipType.cebas.value;
  }

  Map<String, dynamic> toUiMap() => {
        'id': id,
        'familyMemberId': familyMemberId,
        'name': name,
        'cpf': cpf,
        'guardianRelationship': guardianRelationship,
        'schoolId': schoolId,
        'schoolName': schoolName,
        'gradeId': gradeId,
        'gradeName': gradeName,
        'educationLevel': educationLevel,
        'scholarshipType': scholarshipType,
        'highSchoolScholarshipHolder': highSchoolScholarshipHolder,
        'resultStatus': resultStatus,
        'registrationStatus': registrationStatus,
        'processCode': processCode,
        'enrollmentDeadline': enrollmentDeadline?.toIso8601String(),
        'concessionTerm': concessionTerm?.name,
      };

  factory CandidateEntity.fromUiMap(Map<String, dynamic> map) =>
      CandidateEntity.fromJson(map);

  factory CandidateEntity.fromJson(Map<String, dynamic> json) {
    final source = _withNestedStudent(json);

    String? nestedId(dynamic value) {
      if (value is Map) return _asString(value['id']);
      return null;
    }

    String? nestedName(dynamic value) {
      if (value is! Map) return null;
      return (value['name'] ?? value['displayName']) as String?;
    }

    return CandidateEntity(
      id: _asString(source['id']) ?? _asString(source['studentId']),
      familyMemberId: _asString(source['familyMemberId']) ??
          nestedId(source['familyMember']),
      name: source['name'] as String? ??
          source['familyMemberName'] as String? ??
          source['studentName'] as String? ??
          source['personName'] as String? ??
          nestedName(source['familyMember']) ??
          nestedName(source['person']),
      cpf: source['cpf'] as String? ?? source['personCpf'] as String?,
      guardianRelationship: source['guardianRelationship'] as int? ??
          source['guardianRelationshipType'] as int? ??
          source['legalPersonType'] as int?,
      schoolId: _asString(source['schoolId']) ?? nestedId(source['school']),
      schoolName:
          source['schoolName'] as String? ?? nestedName(source['school']),
      gradeId: _asString(source['academicCourseId']) ??
          _asString(source['gradeId']) ??
          _asString(source['schoolGradeId']) ??
          nestedId(source['academicCourse']) ??
          nestedId(source['course']) ??
          nestedId(source['grade']) ??
          nestedId(source['schoolGrade']),
      gradeName: source['gradeName'] as String? ??
          source['academicCourseName'] as String? ??
          source['schoolGradeName'] as String? ??
          source['courseName'] as String? ??
          nestedName(source['academicCourse']) ??
          nestedName(source['course']) ??
          nestedName(source['grade']) ??
          nestedName(source['schoolGrade']),
      educationLevel: _parseInt(source['educationLevel']),
      scholarshipType: _parseInt(source['scholarshipType']),
      highSchoolScholarshipHolder:
          _parseBool(source['highSchoolScholarshipHolder']),
      resultStatus: _statusValue(
        source['resultStatus'] ??
            source['result'] ??
            source['scholarshipResult'],
      ),
      registrationStatus: _statusValue(
        source['registrationStatus'] ?? source['enrollmentStatus'],
      ),
      processCode: _asString(
        source['processCode'] ??
            source['registrationCode'] ??
            source['protocol'],
      ),
      enrollmentDeadline: _date(
        source['enrollmentDeadline'] ??
            source['registrationDeadline'] ??
            source['enrollmentDueDate'] ??
            source['matriculationDeadline'],
      ),
      concessionTerm: _concessionTerm(source),
    );
  }

  static DateTime? _date(dynamic value) {
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static ConcessionTermStatus? _concessionTerm(Map<String, dynamic> source) {
    final nested = source['concessionTerm'] ??
        source['grantTerm'] ??
        source['termOfConcession'];
    if (nested is Map) {
      return _concessionFromMap(
        Map<String, dynamic>.from(nested),
        nested: true,
      );
    }
    if (nested is String) return _concessionFromText(nested);
    return _concessionFromMap(source, nested: false);
  }

  static ConcessionTermStatus? _concessionFromMap(
    Map<String, dynamic> source, {
    required bool nested,
  }) {
    final signed = _parseBool(
      nested
          ? source['signed'] ??
              source['isSigned'] ??
              source['concessionTermSigned']
          : source['concessionTermSigned'] ?? source['isConcessionTermSigned'],
    );
    if (signed == true) return ConcessionTermStatus.signed;

    final pending = _parseBool(
      source['pendingSignature'] ??
          source['requiresSignature'] ??
          source['awaitingSignature'],
    );
    if (pending == true || signed == false) {
      return ConcessionTermStatus.pending;
    }

    final status = nested
        ? source['status'] ?? source['concessionTermStatus']
        : source['concessionTermStatus'] ??
            source['grantTermStatus'] ??
            source['termOfConcessionStatus'];
    final fromStatus = _concessionFromValue(status);
    if (fromStatus != null) return fromStatus;

    final available = _parseBool(
      nested
          ? source['available'] ?? source['canView']
          : source['concessionTermAvailable'],
    );
    if (available == true) return ConcessionTermStatus.available;
    return null;
  }

  static ConcessionTermStatus? _concessionFromValue(dynamic value) {
    if (value == null) return null;
    if (value is Map) {
      final label = value['name'] ?? value['label'] ?? value['description'];
      return _concessionFromText(label?.toString());
    }
    return _concessionFromText(value.toString());
  }

  static ConcessionTermStatus? _concessionFromText(String? raw) {
    final text = raw?.toLowerCase().trim() ?? '';
    if (text.isEmpty || text == 'null') return null;
    if (text.contains('não assin') ||
        text.contains('nao assin') ||
        text.contains('not signed') ||
        text.contains('pend') ||
        text.contains('await')) {
      return ConcessionTermStatus.pending;
    }
    if (text.contains('assinad') || text == 'signed') {
      return ConcessionTermStatus.signed;
    }
    if (text.contains('assin')) return ConcessionTermStatus.pending;
    if (text == 'available' ||
        text.contains('dispon') ||
        text.contains('view') ||
        text.contains('visual')) {
      return ConcessionTermStatus.available;
    }
    return null;
  }

  static Map<String, dynamic> _withNestedStudent(Map<String, dynamic> json) {
    final student = json['student'];
    if (student is! Map) return json;
    final merged = Map<String, dynamic>.from(student);
    json.forEach((key, value) {
      if (key == 'student' || value == null) return;
      merged[key] = value;
    });
    return merged;
  }

  static int? _statusValue(dynamic value) {
    if (value is Map) {
      return _parseInt(value['value'] ?? value['id'] ?? value['status']);
    }
    return _parseInt(value);
  }

  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool? _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final text = value.toLowerCase().trim();
      if (text == 'true' || text == '1') return true;
      if (text == 'false' || text == '0') return false;
    }
    return null;
  }

  static String? _asString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text == 'null') return null;
    return text;
  }
}
