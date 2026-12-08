import '../../../data/http/http_client.dart';
import '../../../domain/entities/announcement_enums.dart';
import '../../../domain/entities/candidate_entity.dart';
import '../../../domain/entities/enrollment_enums.dart';
import '../../../domain/entities/expenses_entity.dart';
import '../../../domain/entities/family_member_entity.dart';
import '../../../domain/entities/group_income_entity.dart';
import '../../../domain/entities/minimum_wage_entity.dart';
import '../../../domain/entities/scholarship_form_entity.dart';
import '../../../domain/usecases/enrollment/load_scholarship_form_usecase.dart';
import '../../../main/flavors.dart';

class RemoteLoadScholarshipFormUsecase implements LoadScholarshipFormUsecase {
  final HttpClient httpClient;

  const RemoteLoadScholarshipFormUsecase({required this.httpClient});

  @override
  Future<ScholarshipFormEntity?> load(String scholarshipId) async {
    try {
      final response = await httpClient.request(
        url: '${Flavor.apiBaseUrl}/v1/scholarships/$scholarshipId',
        method: HttpMethod.get,
      );

      final json = Map<String, dynamic>.from(response as Map);
      final form = ScholarshipFormEntity(
        id: json['id'] as String?,
        processPeriodId: json['processPeriodId'],
        // lógica para adaptar currentStep null em 0 e add + 1
        currentStep: (json['currentStep'] as int? ?? 0) + 1,
        completedStep: json['completedStep'] as int? ?? 0,
        educationLevel:
            EducationLevel.fromValue(json['educationLevel'] as int? ?? 0),
        updatedOnUtc: json['updatedOnUtc'] != null
            ? DateTime.tryParse(json['updatedOnUtc'] as String)
            : null,
        zipCode: json['zipCode'] as String?,
        street: json['street'] as String?,
        number: json['number'] as String?,
        complement: json['complement'] as String?,
        district: json['district'] as String?,
        city: json['city'] as String?,
        state: json['state'] as String?,
        residenceType: ResidenceType.fromValue(json['residenceType'] as int?),
        residenceAreaType:
            ResidenceAreaType.fromValue(json['residenceAreaType'] as int?),
        familyMembers: (json['familyMembers'] as List?)
                ?.map((e) => FamilyMemberEntity.fromJson(
                    Map<String, dynamic>.from(e as Map)))
                .toList() ??
            [],
        groupIncome: _parseGroupIncome(json),
        minimumWage: MinimumWageEntity.fromJson(json['minimumWage']),
        expenses: _parseExpenses(json),
        candidates: _parseCandidates(json),
        announcementId: json['announcementId'] as String? ??
            (json['announcement'] is Map
                ? (json['announcement'] as Map)['id'] as String?
                : null),
      );

      if (form.candidates.isNotEmpty) return form;

      final fromStep = await _loadStepCandidates(scholarshipId);
      if (fromStep.isNotEmpty) return form.copyWith(candidates: fromStep);

      final fromFamily = form.familyMembers
          .where((member) => member.isCandidate == true)
          .map(
            (member) => CandidateEntity(
              id: member.id,
              familyMemberId: member.id,
              name: member.name,
            ),
          )
          .where((candidate) => (candidate.name ?? '').trim().isNotEmpty)
          .toList();
      if (fromFamily.isEmpty) return form;
      return form.copyWith(candidates: fromFamily);
    } on HttpError catch (e) {
      if (e == HttpError.notFound) return null; // 404
      rethrow;
    }
  }

  Future<List<CandidateEntity>> _loadStepCandidates(
      String scholarshipId) async {
    for (final path in [
      '/v1/scholarships/$scholarshipId/step-4/candidates',
      '/v1/scholarships/$scholarshipId/step-4',
    ]) {
      try {
        final response = await httpClient.request(
          url: '${Flavor.apiBaseUrl}$path',
          method: HttpMethod.get,
        );
        final candidates = _parseCandidatePayload(response);
        if (candidates.isNotEmpty) return candidates;
      } on HttpError {
        continue;
      } on ApiException {
        continue;
      }
    }
    return const [];
  }

  List<CandidateEntity> _parseCandidates(Map<String, dynamic> json) {
    final seen = <String>{};
    return _listsIn(json).expand(_candidatesFromList).where((candidate) {
      final key = candidate.id ?? candidate.familyMemberId ?? candidate.name;
      if (key == null || key.isEmpty) return true;
      return seen.add(key);
    }).toList();
  }

  List<CandidateEntity> _parseCandidatePayload(dynamic response) {
    if (response is List) return _candidatesFromList(response);
    if (response is Map) {
      return _parseCandidates(Map<String, dynamic>.from(response));
    }
    return const [];
  }

  List<List<dynamic>> _listsIn(Map<String, dynamic> json) {
    const keys = [
      'students',
      'candidates',
      'scholarshipCandidates',
      'scholarshipStudents',
    ];
    final lists = <List<dynamic>>[];

    void collect(Map<String, dynamic> source) {
      for (final key in keys) {
        final value = source[key];
        if (value is List) lists.add(value);
        if (value is Map) {
          final nested = Map<String, dynamic>.from(value);
          for (final inner in const ['items', 'values', r'$values', 'data']) {
            final list = nested[inner];
            if (list is List) lists.add(list);
          }
        }
      }
    }

    collect(json);
    final step = json['step4'] ?? json['stepFour'];
    if (step is Map) collect(Map<String, dynamic>.from(step));
    return lists;
  }

  List<CandidateEntity> _candidatesFromList(List<dynamic> raw) {
    return raw.whereType<Map>().map((item) {
      return CandidateEntity.fromJson(Map<String, dynamic>.from(item));
    }).where((candidate) {
      final name = candidate.name?.trim() ?? '';
      final id = candidate.id?.trim() ?? '';
      return name.isNotEmpty || id.isNotEmpty;
    }).toList();
  }

  ExpensesEntity? _parseExpenses(Map<String, dynamic> json) {
    final expenses = ExpensesEntity.fromJson(json);
    final amounts = expenses.toJson()
      ..remove('educationSpendings')
      ..remove('schoolTransportAmount');
    final hasData = expenses.schoolTransportType != null ||
        expenses.educationSpendings.isNotEmpty ||
        amounts.isNotEmpty;
    return hasData ? expenses : null;
  }

  GroupIncomeEntity _parseGroupIncome(Map<String, dynamic> json) {
    return GroupIncomeEntity(
      hasRentalPropertyValues: json['hasRentalPropertyValues'] as bool?,
      propertysAmount: _parseDouble(json['propertysAmount']),
      financialHelpType: json['financialHelpType'] as int?,
      financialHelpAmount: _parseDouble(json['financialHelpAmount']),
      financialHelper: json['financialHelper'] as String?,
      isGovernmentBeneficiary: json['isGovernmentBeneficiary'] as bool?,
      governmentProgramDescription:
          json['governmentProgramDescription'] as String?,
      governmentProgramAmount: _parseDouble(json['governmentProgramAmount']),
      hasProprietys: json['hasProprietys'] as bool?,
      hasFinancing: json['hasFinancing'] as bool?,
      hasVehicles: json['hasVehicles'] as bool?,
      properties: (json['properties'] as List?)
              ?.map((e) =>
                  PropertyEntity.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      financings: (json['financings'] as List?)
              ?.map((e) =>
                  FinancingEntity.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      vehicles: (json['vehicles'] as List?)
              ?.map((e) =>
                  VehicleEntity.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
