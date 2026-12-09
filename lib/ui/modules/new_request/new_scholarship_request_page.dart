import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/announcement_enums.dart';
import '../../../domain/entities/available_announcement_entity.dart';
import '../../../domain/entities/candidate_entity.dart';
import '../../../domain/entities/enrollment_enums.dart';
import '../../../domain/entities/family_member_entity.dart';
import '../../../domain/entities/scholarship_proof_entity.dart';
import '../../../domain/entities/school_entity.dart';
import '../../../domain/helpers/app_constants.dart';
import '../../../domain/usecases/candidate/delete_candidate_usecase.dart';
import '../../../domain/usecases/candidate/load_process_period_schools_usecase.dart';
import '../../../domain/usecases/candidate/save_candidate_usecase.dart';
import '../../../domain/usecases/documents/load_proofs_usecase.dart';
import '../../../domain/usecases/enrollment/delete_family_member_usecase.dart';
import '../../../domain/usecases/enrollment/set_scholarship_step_usecase.dart';
import '../../../main/di/injection_container.dart';
import '../../../main/factories/pages/new_scholarship_request/new_scholarship_request_presenter_factory.dart';
import '../../../main/factories/usecases/enrollment/enrollment_usecase_factories.dart';
import '../../../main/i18n/app_i18n.dart';
import '../../../main/routes/routes.dart';
import '../../../presentation/mixins/mixins.dart';
import '../../../share/current_account.dart';
import '../../components/components.dart';
import '../../helpers/themes/themes.dart';
import 'dev_navigation_overrides.dart';
import 'helpers/proof_group.dart';
import 'new_scholarship_request_presenter.dart';
import 'steps/candidate/candidate_add_page.dart';
import 'steps/candidate/candidate_step.dart';
import 'steps/declaration/declaration_password_dialog.dart';
import 'steps/declaration/declaration_step.dart';
import 'steps/documents/document_group_detail_page.dart';
import 'steps/documents/document_group_item.dart';
import 'steps/documents/document_upload_record.dart';
import 'steps/documents/documents_step.dart';
import 'steps/expenses/expenses_housing_sub_step.dart';
import 'steps/expenses/expenses_step.dart';
import 'steps/family/member_registration_page.dart';
import 'steps/family/member_registration_view_model.dart';
import 'steps/family/sub_steps/member_registration_family_members_sub_step.dart';
import 'steps/family/widgets/member_registration_dialogs.dart';
import 'steps/housing/housing_step.dart';
import 'widgets/scholarship_step_indicator.dart';

class NewScholarshipRequestPage extends StatefulWidget {
  final NewScholarshipRequestPresenter? presenter;
  final String processPeriodId;
  final String? scholarshipId;
  final DateTime? submissionDeadline;
  final List<AnnouncementSchoolEntity> announcementSchools;
  final int? processYear;
  final String? announcementId;
  final EducationLevel? educationLevel;

  const NewScholarshipRequestPage({
    super.key,
    this.presenter,
    required this.processPeriodId,
    this.scholarshipId,
    this.submissionDeadline,
    this.announcementSchools = const [],
    this.processYear,
    this.announcementId,
    this.educationLevel,
  });

  @override
  State<NewScholarshipRequestPage> createState() =>
      _NewScholarshipRequestPageState();
}

class _NewScholarshipRequestPageState extends State<NewScholarshipRequestPage> {
  int _currentStep = 1;
  int _currentSubStep = 0;
  // ignore: unused_field
  bool _isInitializing = true;
  late final MemberRegistrationViewModel _familyStepVm;

  late final NewScholarshipRequestPresenter _presenter;
  late final ScrollController _stepScrollController;
  final GlobalKey<ExpensesStepState> _expensesStepKey =
      GlobalKey<ExpensesStepState>();
  final GlobalKey<CandidateStepState> _candidateStepKey =
      GlobalKey<CandidateStepState>();
  final GlobalKey<DocumentsStepState> _documentsStepKey =
      GlobalKey<DocumentsStepState>();

  List<Map<String, dynamic>> _registeredCandidates = [];
  bool _candidatesHydrated = false;
  List<String> _registeredFamilyMemberNames = [];
  final Map<String, Map<String, DocumentUploadRecord>>
      _uploadedDocumentsByGroup = {};
  List<SchoolEntity> _schools = [];

  List<ScholarshipProofEntity> _proofs = [];

  // ignore: unused_field
  bool _isLoadingSchools = false;

  bool _isNavigating = false;

  bool _isLoadingProofs = false;

  bool _declarationAccepted = false;

  static const int _totalSteps = 6;

  final _deleteFamilyMember = makeRemoteDeleteFamilyMember();

  final _setScholarshipStep = makeRemoteSetScholarshipStep();

  final _saveCandidate = makeRemoteSaveCandidate();

  final _deleteCandidate = makeRemoteDeleteCandidate();

  // ---------------------------------------------------------------------------
  // TODO(dev): ATALHO TEMPORÁRIO — documente/remova ao finalizar a tela Documentos
  // true  => no hot restart, abre direto na etapa 5 (Documentos)
  // false => fluxo normal (começar na etapa 1)
  // Só vale em debug (kDebugMode); release/prod ignoram.
  // ---------------------------------------------------------------------------
  static const bool _kDebugJumpToDocumentsStep = false;

  @override
  void initState() {
    super.initState();
    _presenter = widget.presenter ??
        makeNewRequestPresenter(
          processPeriodId: widget.processPeriodId,
          scholarshipId: widget.scholarshipId,
          educationLevel: widget.educationLevel,
        );
    _familyStepVm = MemberRegistrationViewModel(
      isHigherEducation: widget.educationLevel == EducationLevel.higher,
    );
    _presenter.stepSubSteps;
    _stepScrollController = ScrollController();
    _presenter.currentStepStream.listen((s) {
      if (!mounted) return;
      _resetStepScroll();
      _familyStepVm.isHigherEducation = _isHigherEducation;
      setState(() {
        _currentStep = s;
        _isInitializing = false;
        _hydrateCandidatesFromForm();
      });
      if (s == 5) _loadProofs();
    });
    _presenter.currentSubStepStream.listen((s) {
      if (!mounted) return;
      _resetStepScroll();
      setState(() => _currentSubStep = s);
    });

    // TODO(dev): remover junto com `_kDebugJumpToDocumentsStep` acima
    if (kDebugMode && _kDebugJumpToDocumentsStep) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _presenter.goToStep(5);
      });
    }

    _loadSchools();
  }

  bool get _isHigherEducation =>
      _presenter.form.educationLevel == EducationLevel.higher ||
      widget.educationLevel == EducationLevel.higher;

  EducationLevel? get _registrationEducationLevel => _isHigherEducation
      ? EducationLevel.higher
      : _presenter.form.educationLevel;

  bool get _canSendAllDocuments {
    final groups = _buildDocumentGroups();
    return groups.isNotEmpty && groups.every((g) => g.isComplete);
  }

  @override
  void dispose() {
    _stepScrollController.dispose();
    super.dispose();
  }

  void _resetStepScroll() {
    if (!_stepScrollController.hasClients) return;
    _stepScrollController.jumpTo(0);
  }

  // ignore: unused_element
  void _goToStep(int step) {
    _presenter.goToStep(step);
  }

  bool _isAdvanceToExpensesResult(Object? result) {
    if (result == kAdvanceToExpensesResult) return true;
    if (result is Map) {
      return result['action'] == kAdvanceToExpensesResult;
    }
    return false;
  }

  List<String> _familyMemberNamesFromResult(Object? result) {
    if (result is! Map) return const [];
    final names = result['familyMemberNames'];
    if (names is! List) return const [];
    return names
        .map((n) => n?.toString().trim() ?? '')
        .where((n) => n.isNotEmpty)
        .toList();
  }

  List<FamilyMemberEntity> _familyMembersForExpenses() {
    final byId = <String, FamilyMemberEntity>{
      for (final member in _presenter.familyMembers) member.id!: member,
    };

    // Nomes vindos do fluxo anterior sem id ainda entram só como label.
    for (final name in _registeredFamilyMemberNames) {
      final trimmed = name.trim();
      if (trimmed.isEmpty) continue;
      final alreadyListed = byId.values.any((m) => m.name?.trim() == trimmed);
      if (alreadyListed) continue;
      byId['name:$trimmed'] = FamilyMemberEntity(
        id: '',
        name: trimmed,
        maritalStatus: 0,
      );
    }

    return byId.values.toList();
  }

  double _calculatePropertyFinancing() {
    final properties = _presenter.form.groupIncome?.properties ?? [];
    return properties.fold(0.0, (sum, p) {
      return sum + (p.installmentAmount ?? 0.0);
    });
  }

  double _calculateVehicleFinancing() {
    final vehicles = _presenter.form.groupIncome?.vehicles ?? [];
    return vehicles.fold(0.0, (sum, v) {
      return sum + (v.installmentAmount ?? 0.0);
    });
  }

  Future<void> _handleNext() async {
    if (DevNavigationOverrides.allowAdvanceWithoutFill) {
      _presenter.next();
      return;
    }

    if (_currentStep == 3) {
      final expensesState = _expensesStepKey.currentState;
      if (expensesState == null || !expensesState.validateCurrentSubStep()) {
        return;
      }

      final totalSubSteps = _presenter.stepSubSteps[3] ?? expensesSubStepCount;
      if (_currentSubStep >= totalSubSteps) {
        await _presenter.submitStep3(expensesState.buildExpensesEntity());
        return;
      }
    }

    if (_currentStep == 4) {
      await _handleCandidateStepNext();
      return;
    }
    _presenter.next();
  }

  String? _familyMemberId(FamilyMemberEntity member) => member.id;

  List<FamilyMemberEntity> _requiredScholarshipCandidates() =>
      _presenter.familyMembers.where((m) => m.isCandidate == true).toList();

  List<FamilyMemberEntity> _missingScholarshipCandidates() {
    final addedIds =
        _candidateStepKey.currentState?.addedMemberIds.toSet() ?? {};
    return _requiredScholarshipCandidates()
        .where((member) => !addedIds.contains(_familyMemberId(member)))
        .toList();
  }

  Future<void> _handleCandidateStepNext() async {
    _syncRegisteredCandidates();
    final candidates = List<Map<String, dynamic>>.from(
      _candidateStepKey.currentState?.candidates ?? _registeredCandidates,
    );

    final missing = _missingScholarshipCandidates();
    if (missing.isNotEmpty) {
      await _showMissingCandidatesDialog(missing);
      return;
    }

    if (candidates.isEmpty) {
      await _showMissingCandidatesDialog(_requiredScholarshipCandidates());
      return;
    }

    if (_isHigherEducation && candidates.length > 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppI18n.current.higherEducationSingleCandidateHint),
        ),
      );
      return;
    }

    final acknowledged = await _showCandidateAwarenessDialog();
    if (acknowledged != true || !mounted) return;

    await _presenter.submitStep4(
      _candidateStepKey.currentState?.candidates
              .map((c) => CandidateEntity.fromJson(c))
              .toList() ??
          [],
    );
  }

  void _hydrateCandidatesFromForm() {
    if (_candidatesHydrated) return;
    _candidatesHydrated = true;
    if (_presenter.form.candidates.isEmpty) return;
    _registeredCandidates =
        _presenter.form.candidates.map((e) => e.toUiMap()).toList();
  }

  void _syncRegisteredCandidates() {
    final stepCandidates = _candidateStepKey.currentState?.candidates;
    if (stepCandidates != null) {
      _registeredCandidates = List<Map<String, dynamic>>.from(stepCandidates);
    }
  }

  String _formatCpf(String cpf) {
    final clean = cpf.replaceAll(RegExp(r'\D'), '');
    if (clean.length != 11) return cpf;
    return '${clean.substring(0, 3)}.${clean.substring(3, 6)}.${clean.substring(6, 9)}-${clean.substring(9)}';
  }

  void _syncFamilyMembersToVm() {
    _familyStepVm.isHigherEducation = _isHigherEducation;
    _familyStepVm.addedFamilyMembers.clear();
    _familyStepVm.familyMemberEntities.clear();

    final sorted = [..._presenter.form.familyMembers]..sort((a, b) {
        if (a.isResponsible == true) return -1;
        if (b.isResponsible == true) return 1;
        return 0;
      });

    for (final member in sorted) {
      _familyStepVm.familyMemberEntities.add(member);
      _familyStepVm.addedFamilyMembers.add({
        'id': member.id,
        'cpf': _formatCpf(member.personCpf ?? ''),
        'name': member.name ?? '',
        'dob': member.personBirthDate != null
            ? DateFormat('dd/MM/yyyy').format(member.personBirthDate!)
            : '',
        'maritalStatus':
            MaritalStatus.fromValue(member.maritalStatus)?.label ?? '',
        'isScholarshipCandidate': member.isCandidate ?? false,
        'isResponsible': member.isResponsible ?? false,
        'kinshipType': member.kinshipType,
        'occupations': member.occupations
            .map((o) => {
                  'occupationTypeId': o.occupationTypeId,
                  'monthlyIncome': o.monthlyIncome?.toString() ?? '0',
                })
            .toList(),
      });
    }
  }

  MemberRegistrationViewModel _getMemberRegistrationVm() {
    _syncFamilyMembersToVm();
    return _familyStepVm;
  }

  Future<void> _showMissingCandidatesDialog(
    List<FamilyMemberEntity> missing,
  ) async {
    final i18n = AppI18n.current;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundLight,
        title: Text(
          i18n.familyConfirmDialogTitle,
          style: AppTextStyles.titleLarge,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                i18n.candidateMissingDialogIntro,
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 16),
              for (final member in missing)
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Text(
                    '• ${_formatCpf(member.personCpf ?? '-')} - ${member.name ?? ''}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              i18n.familyConfirmDialogReview,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showCandidateAwarenessDialog() {
    final i18n = AppI18n.current;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundLight,
        title: Text(
          i18n.familyConfirmDialogTitle,
          style: AppTextStyles.titleLarge,
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '• ${i18n.candidateAwareDialogBullet1}',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 12),
            Text(
              '• ${i18n.candidateAwareDialogBullet2}',
              style: AppTextStyles.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              i18n.createAccountDialogDoneButton,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _onDeleteCandidate(String candidateId) async {
    final scholarshipId = _presenter.form.id;
    if (scholarshipId == null || candidateId.isEmpty) return true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await _deleteCandidate.delete(DeleteCandidateParams(
        scholarshipId: scholarshipId,
        studentId: candidateId,
      ));
      if (!mounted) return false;
      Navigator.of(context).pop();
      return true;
    } on DeleteCandidateException catch (e) {
      if (!mounted) return false;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
      return false;
    }
  }

  int get _processYear {
    if (widget.processYear != null) return widget.processYear!;
    final now = DateTime.now();
    return now.month >= AppConstants.initialMonthForEditalRelease
        ? now.year + 1
        : now.year;
  }

  List<CandidateFamilyMemberOption> _eligibleFamilyMembers() {
    return _requiredScholarshipCandidates()
        .map(
          (member) => CandidateFamilyMemberOption(
            id: _familyMemberId(member) ?? '',
            name: member.name ?? '',
            cpf: member.personCpf,
            birthDate: member.personBirthDate,
          ),
        )
        .toList();
  }

  List<DocumentGroupItem> _buildDocumentGroups() {
    if (_proofs.isEmpty) return [];

    final Map<String, ProofGroup> groups = {};
    for (final proof in _proofs) {
      String groupId;
      String groupTitle;
      DocumentGroupType groupType;

      switch (proof.proofReference) {
        case ScholarshipProofReference.familyGroup:
          groupId = 'family';
          groupTitle = AppI18n.current.familyInfoGroupTitle;
          groupType = DocumentGroupType.family;
          break;

        case ScholarshipProofReference.candidate:
          groupId = proof.familyMemberId ?? proof.studentId ?? 'candidate';
          groupTitle =
              proof.contextLabel ?? proof.familyMemberName ?? 'Candidato';
          groupType = DocumentGroupType.candidate;
          break;

        case ScholarshipProofReference.familyMember:
          final isCandidateMember = _proofs.any((p) =>
              p.proofReference == ScholarshipProofReference.candidate &&
              p.familyMemberId == proof.familyMemberId);

          if (isCandidateMember) {
            groupId = proof.familyMemberId ?? 'member';
            groupTitle =
                proof.contextLabel ?? proof.familyMemberName ?? 'Membro';
            groupType = DocumentGroupType.candidate; // ← tipo candidato
          } else {
            // Membro comum — grupo separado
            groupId = proof.familyMemberId ?? 'member';
            groupTitle =
                proof.familyMemberName ?? proof.contextLabel ?? 'Membro';
            groupType = DocumentGroupType.member;
          }
          break;

        default:
          groupId = proof.familyMemberId ?? 'family';
          groupTitle =
              proof.familyMemberName ?? AppI18n.current.familyInfoGroupTitle;
          groupType = proof.familyMemberId != null
              ? DocumentGroupType.member
              : DocumentGroupType.family;
      }

      groups
          .putIfAbsent(
              groupId,
              () => ProofGroup(
                    id: groupId,
                    title: groupTitle,
                    type: groupType,
                  ))
          .addProof(proof);
    }

    // Ordena: família primeiro, depois candidatos, depois membros
    final sorted = groups.values.toList()
      ..sort((a, b) {
        final order = {
          DocumentGroupType.family: 0,
          DocumentGroupType.candidate: 1,
          DocumentGroupType.member: 2,
        };
        return (order[a.type] ?? 3).compareTo(order[b.type] ?? 3);
      });

    return sorted
        .map((g) => DocumentGroupItem(
              id: g.id,
              title: g.title,
              type: g.type,
              totalDocuments: g.totalSlots,
              uploadedDocuments: g.uploadedSlots,
            ))
        .toList();
  }

  int _uploadedCount(String groupId) =>
      _uploadedDocumentsByGroup[groupId]?.length ?? 0;

  // ignore: unused_element
  DocumentGroupItem _withUploadProgress(DocumentGroupItem group) =>
      group.copyWith(uploadedDocuments: _uploadedCount(group.id));

  // TODO: Verificar para remover isso depois;
  DateTime? get _submissionDeadline => DateTime(2026, 4, 1);

  String? get _formattedSubmissionDeadline {
    final deadline = _submissionDeadline;
    if (deadline == null) return null;

    final day = deadline.day.toString().padLeft(2, '0');
    final month = deadline.month.toString().padLeft(2, '0');
    return '$day/$month/${deadline.year}';
  }

  Future<void> _confirmDocumentsBack() async {
    final i18n = AppI18n.current;

    await EbolsaDialogWithCancel.show(
      context: context,
      title: i18n.familyConfirmDialogTitle,
      description:
          '${i18n.documentsBackDialogBody}\n\n${i18n.documentsBackDialogQuestion}',
      actions: [
        EbolsaDialogAction(
          label: i18n.answerNo,
          onPressed: () {},
        ),
        EbolsaDialogAction(
          label: i18n.documentsBackDialogConfirm,
          isDanger: true,
          onPressed: _goBackFromDocuments,
        ),
      ],
    );
  }

  Future<void> _confirmGoHome() async {
    final i18n = AppI18n.current;

    // Step 5 — dialog com aviso de prazo
    if (_currentStep == 5) {
      await _confirmDocumentsGoHome();
      return;
    }

    await EbolsaDialogWithCancel.show(
      context: context,
      title: i18n.familyConfirmDialogTitle,
      description: i18n.goHomeDialogBody,
      actions: [
        EbolsaDialogAction(
          label: i18n.answerNo,
          isPrimary: true,
          onPressed: () {},
        ),
        EbolsaDialogAction(
          label: i18n.answerYes,
          onPressed: () {
            Navigator.of(context).pop('home');
          },
        ),
      ],
    );
  }

  Future<void> _confirmDocumentsGoHome() async {
    final i18n = AppI18n.current;
    final deadline = _formattedSubmissionDeadline;
    if (deadline == null) return;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundLight,
        title: Text(
          i18n.familyConfirmDialogTitle,
          style: AppTextStyles.titleLarge,
        ),
        content: Text.rich(
          TextSpan(
            style: AppTextStyles.bodyMedium,
            children: [
              TextSpan(text: i18n.documentsHomeDialogBodyPrefix),
              TextSpan(
                text: deadline,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(text: i18n.documentsHomeDialogBodySuffix),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (!mounted) return;
              Navigator.of(this.context).popUntil((route) => route.isFirst);
              Modular.to.navigate(Routes.home);
            },
            child: Text(
              i18n.documentsHomeDialogConfirm,
              style: AppTextStyles.m3LabelLarge.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onBack() async {
    if (_currentStep <= 1) {
      Navigator.of(context).pop();
      return;
    }

    final isFirstSubStep = _currentSubStep == 1;
    final shouldCallStepEndpoint = isFirstSubStep && _presenter.form.id != null;

    if (shouldCallStepEndpoint) {
      setState(() => _isNavigating = true);
      try {
        await _setScholarshipStep.set(SetScholarshipStepParams(
          scholarshipId: _presenter.form.id!,
          step: _currentStep - 1,
        ));
      } catch (_) {
      } finally {
        if (mounted) setState(() => _isNavigating = false);
      }
    }

    _presenter.previous();
  }

  void _onAppBarBackPressed() {
    if (_currentStep == 5) {
      _confirmDocumentsBack();
      return;
    }
    if (_currentStep > 1) {
      _presenter.previous();
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _goBackFromDocuments() async {
    final id = _presenter.form.id;
    if (id != null && id.isNotEmpty) {
      setState(() => _isNavigating = true);
      try {
        await _setScholarshipStep.set(SetScholarshipStepParams(
          scholarshipId: id,
          step: _currentStep - 1,
        ));
      } catch (_) {
      } finally {
        if (mounted) setState(() => _isNavigating = false);
      }
    }
    if (!mounted) return;
    _presenter.previous();
  }

  Future<void> _onDeleteMember(int index) async {
    final memberId = _familyStepVm.addedFamilyMembers[index]['id'] as String?;

    final member = memberId != null
        ? _presenter.form.familyMembers.firstWhere(
            (m) => m.id == memberId,
            orElse: () => _presenter.form.familyMembers[index],
          )
        : _presenter.form.familyMembers[index];

    // Dialog de confirmação
    EbolsaDialog.show(
      context: context,
      title: AppI18n.current.deleteMemberDialogTitle,
      description: AppI18n.current.deleteMemberDialogDescription,
      actions: [
        EbolsaDialogAction(
          label: AppI18n.current.deleteMemberDialogCancel,
          onPressed: () {},
        ),
        EbolsaDialogAction(
          label: AppI18n.current.deleteMemberDialogConfirm,
          isPrimary: false,
          isDanger: true,
          onPressed: () async {
            // Sem id → só remove localmente (membro ainda não enviado ao backend)
            if ((member.id?.isEmpty ?? true) || _presenter.form.id == null) {
              _removeLocalMemberById(member.id);
              return;
            }

            if (!mounted) return;
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const Center(
                child: CircularProgressIndicator(),
              ),
            );

            try {
              await _deleteFamilyMember.delete(DeleteFamilyMemberParams(
                scholarshipId: _presenter.form.id!,
                memberId: member.id!,
              ));

              if (!mounted) return;
              Navigator.of(context).pop();

              _removeLocalMemberById(member.id);
            } on DeleteFamilyMemberException catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(e.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
        ),
      ],
    );
  }

  void _removeLocalMemberById(String? memberId) {
    // Remove do form e atualiza o draft
    final updatedMembers =
        _presenter.form.familyMembers.where((m) => m.id != memberId).toList();
    _presenter.updateFamilyMembers(updatedMembers);
    setState(() {});
  }

  Future<void> _openDocumentGroupDetail(DocumentGroupItem group) async {
    final groups = _buildDocumentGroups();
    final index = groups.indexWhere((item) => item.id == group.id);
    if (index < 0) return;

    final proofsByGroup = <String, List<ScholarshipProofEntity>>{};
    for (final g in groups) {
      proofsByGroup[g.id] = _getProofsForGroup(g.id);
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DocumentGroupDetailPage(
          groups: groups,
          initialIndex: index,
          submissionDeadline: _submissionDeadline,
          proofsByGroup: proofsByGroup,
          scholarshipId: _presenter.form.id ?? '',
          onRefresh: _refreshProofsByGroup,
        ),
      ),
    );

    await _loadProofs();
    setState(() {});
  }

  List<ScholarshipProofEntity> _getProofsForGroup(String groupId) {
    return _proofs.where((proof) {
      switch (proof.proofReference) {
        case ScholarshipProofReference.familyGroup:
          return groupId == 'family';
        case ScholarshipProofReference.candidate:
        case ScholarshipProofReference.familyMember:
          return proof.familyMemberId == groupId;
        default:
          return proof.familyMemberId == groupId ||
              (proof.familyMemberId == null && groupId == 'family');
      }
    }).toList();
  }

  Future<void> _loadSchools() async {
    setState(() => _isLoadingSchools = true);
    try {
      _schools = await makeRemoteLoadProcessPeriodSchools().load(
        LoadProcessPeriodSchoolsParams(
          processPeriodId: widget.processPeriodId,
        ),
      );
    } on LoadProcessPeriodSchoolsException catch (_) {
      if (!mounted) return;
    } finally {
      if (mounted) setState(() => _isLoadingSchools = false);
    }
  }

  Future<void> _loadProofs() async {
    final scholarshipId = _presenter.form.id;
    if (scholarshipId == null) return;

    setState(() => _isLoadingProofs = true);
    try {
      _proofs = await makeRemoteLoadProofs().load(scholarshipId);
      setState(() {});
    } on LoadProofsException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _isLoadingProofs = false);
    }
  }

  Future<void> _openCandidateAddPage() async {
    final alreadyAdded = _candidateStepKey.currentState?.candidates.length ?? 0;
    if (_missingScholarshipCandidates().isEmpty) return;
    if (_isHigherEducation && alreadyAdded >= 1) return;

    final result = await Navigator.of(context).push<Map<String, dynamic>?>(
      MaterialPageRoute(
        builder: (_) => CandidateAddPage(
          eligibleMembers: _eligibleFamilyMembers(),
          schools: _schools,
          processPeriodId: widget.processPeriodId,
          processYear: _processYear,
          isHigherEducation: _isHigherEducation,
          preferSelfCandidate:
              _isHigherEducation && _presenter.familyMembers.length == 1,
          excludedMemberIds:
              _candidateStepKey.currentState?.addedMemberIds ?? [],
        ),
      ),
    );

    if (!mounted || result == null) return;

    final scholarshipId = _presenter.form.id;
    if (scholarshipId == null) {
      _candidateStepKey.currentState?.addCandidate(result);
      _syncRegisteredCandidates();
      setState(() {});
      return;
    }

    // Mostra loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final isHigher = _isHigherEducation;
      final educationLevel =
          isHigher ? EducationLevel.higher : _presenter.form.educationLevel;

      final studentId = await _saveCandidate.save(SaveCandidateParams(
        scholarshipId: scholarshipId,
        familyMemberId: result['familyMemberId'] as String,
        schoolId: result['schoolId'] as String,
        academicCourseId: result['gradeId'] as String,
        legalPersonType: result['guardianRelationship'] as int,
        educationLevel: educationLevel?.value ?? EducationLevel.basic.value,
        scholarshipType:
            result['scholarshipType'] as int? ?? ScholarshipType.cebas.value,
        completedGraduation: isHigher
            ? (result['completedGraduation'] as bool? ?? false)
            : false,
        currentlyEnrolledInGraduation: isHigher
            ? (result['currentlyEnrolledInGraduation'] as bool? ?? false)
            : false,
        highSchoolScholarshipHolder:
            result['highSchoolScholarshipHolder'] as bool?,
      ));

      if (!mounted) return;
      Navigator.of(context).pop(); // fecha loading

      // Adiciona ao state com o id retornado
      final candidateWithId = {...result, 'id': studentId};
      _candidateStepKey.currentState?.addCandidate(candidateWithId);
      _syncRegisteredCandidates();
      setState(() {});
    } on SaveCandidateException catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _syncCandidatesToDraft() async {
    final candidates = _candidateStepKey.currentState?.candidates ?? [];
    final entities =
        candidates.map((c) => CandidateEntity.fromJson(c)).toList();
    await _presenter.updateCandidates(entities);
  }

  Future<void> _confirmSendDocuments() async {
    final i18n = AppI18n.current;

    await EbolsaDialogWithCancel.show(
      context: context,
      title: i18n.documentSendConfirmTitle,
      description: i18n.documentSendConfirmDescription,
      actions: [
        EbolsaDialogAction(
          label: i18n.documentSendConfirmNegativeButton,
          onPressed: () {},
        ),
        EbolsaDialogAction(
          label: i18n.documentSendConfirmPositiveButton,
          isPrimary: true,
          onPressed: _presenter.submitStep5,
        ),
      ],
    );
  }

  Future<void> _onConfirmDeclaration() async {
    final success = await DeclarationPasswordDialog.show(
      context,
      onSubmit: (password) => _presenter.submitStep6(password: password),
    );

    if (success != true || !mounted) return;

    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<Map<String, List<ScholarshipProofEntity>>>
      _refreshProofsByGroup() async {
    await _loadProofs();
    return {
      for (final g in _buildDocumentGroups()) g.id: _getProofsForGroup(g.id),
    };
  }

  bool _canAdvanceCurrentStep() {
    if (DevNavigationOverrides.allowAdvanceWithoutFill) return true;

    switch (_currentStep) {
      case 1:
        return _presenter.isStep1Complete();
      case 2:
        final members = _presenter.familyMembers;
        if (members.isEmpty) return false;
        if (!_isHigherEducation) return true;
        return members.where((member) => member.isCandidate == true).length ==
            1;
      case 3:
        return _expensesStepKey.currentState?.canAdvanceCurrentSubStep() ??
            false;
      case 4:
        final candidates =
            _candidateStepKey.currentState?.candidates ?? _registeredCandidates;
        return candidates.isNotEmpty;
      default:
        return true;
    }
  }

  Widget _buildReactiveStepFooter() {
    if (_currentStep == 1) {
      return ListenableBuilder(
        listenable: Listenable.merge([
          _presenter.cepListenable,
          _presenter.numberListenable,
          _presenter.addressListenable,
          _presenter.neighborhoodListenable,
          _presenter.cityListenable,
          _presenter.stateListenable,
          _presenter.residenceAreaListenable,
          _presenter.housingTypeListenable,
        ]),
        builder: (context, _) => _buildStepFooter(),
      );
    }

    return _buildStepFooter();
  }

  Widget _buildStepFooter() {
    if (_currentStep == 5) {
      final canSend = _canSendAllDocuments;

      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _confirmDocumentsBack,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(color: Color(0xFFB9BDC6)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(
                  'Voltar',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: EbolsaButton(
                onPressed: canSend ? _confirmSendDocuments : null,
                label: AppI18n.current.documentsSendAllAction,
              ),
            ),
          ],
        ),
      );
    }

    if (_currentStep == 6) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: EbolsaButton(
          onPressed: _declarationAccepted ? _onConfirmDeclaration : null,
          label: AppI18n.current.confirmAction,
        ),
      );
    }

    if (_currentStep == 2 || _currentStep == 3 || _currentStep == 4) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _onBack,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(color: Color(0xFFB9BDC6)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(
                  'Voltar',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: EbolsaButton(
                onPressed: _canAdvanceCurrentStep()
                    ? () async {
                        if (_currentStep == 2) {
                          final confirmed = await MemberRegistrationDialogs
                              .showFamilyMembersConfirmDialog(
                                  context, _familyStepVm);
                          if (confirmed == true && mounted) {
                            final result =
                                await Navigator.of(context).push<Object?>(
                              MaterialPageRoute(
                                builder: (_) => MemberRegistrationPage(
                                  scholarshipId: _presenter.form.id ?? '',
                                  processPeriodId: widget.processPeriodId,
                                  initialFamilyMembers:
                                      _presenter.form.familyMembers,
                                  educationLevel: _registrationEducationLevel,
                                  initialSubStep: 5,
                                  residenceType: _presenter.form.residenceType,
                                  minimumWage: _presenter.form.minimumWage,
                                ),
                              ),
                            );
                            await _presenter.reloadFamilyDataFromDraft();
                            if (_isAdvanceToExpensesResult(result) && mounted) {
                              _presenter
                                  .next(); // só avança para step 3 quando finalizar tudo
                            }
                          }
                        } else {
                          await _handleNext();
                        }
                      }
                    : null,
                label: _currentStep < _totalSteps ? 'Avançar' : 'Finalizar',
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: EbolsaButton(
        onPressed: _canAdvanceCurrentStep()
            ? () {
                if (_currentStep == 1) {
                  _presenter.submitStep1();
                } else {
                  _presenter.next();
                }
              }
            : null,
        label: _currentStep < _totalSteps ? 'Avançar' : 'Finalizar',
        isSecondary: false,
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 1:
        return ValueListenableBuilder<Map<String, String?>>(
          valueListenable: _presenter.fieldErrorsListenable,
          builder: (context, errors, _) {
            return HousingStep(
              currentSubStep: _currentSubStep,
              cepController: _presenter.cepController,
              numberController: _presenter.numberController,
              complementController: _presenter.complementController,
              addressController: _presenter.addressController,
              neighborhoodController: _presenter.neighborhoodController,
              cityController: _presenter.cityController,
              stateListenable: _presenter.stateListenable,
              residenceAreaListenable: _presenter.residenceAreaListenable,
              housingTypeListenable: _presenter.housingTypeListenable,
              onStateChanged: _presenter.updateStateValue,
              onResidenceAreaChanged: _presenter.updateResidenceArea,
              onHousingTypeChanged: (v) => _presenter.updateHousingTypeEnum(v),
              onZipCodeComplete: _presenter.lookupZipCode,
              onClearAddressFields: _presenter.clearAddressFields,
              cepError: errors['cep'],
              numberError: errors['number'],
              addressError: errors['address'],
              neighborhoodError: errors['neighborhood'],
              cityError: errors['city'],
              stateError: errors['state'],
              residenceAreaError: errors['residenceArea'],
              housingTypeError: errors['housingType'],
              isPopulating: _presenter.isPopulating,
            );
          },
        );

      case 2:
        return MemberRegistrationFamilyMembersSubStep(
          vm: _getMemberRegistrationVm(),
          onAddMember: () async {
            final result = await Navigator.of(context).push<Object?>(
              MaterialPageRoute(
                builder: (_) => MemberRegistrationPage(
                  scholarshipId: _presenter.form.id ?? '',
                  processPeriodId: widget.processPeriodId,
                  initialFamilyMembers: _presenter.form.familyMembers,
                  educationLevel: _registrationEducationLevel,
                  residenceType: _presenter.form.residenceType,
                  minimumWage: _presenter.form.minimumWage,
                ),
              ),
            );
            await _presenter.reloadFamilyDataFromDraft();
            if (!mounted) return;
            if (_isAdvanceToExpensesResult(result)) {
              final names = _familyMemberNamesFromResult(result);
              if (names.isNotEmpty) _registeredFamilyMemberNames = names;
              _presenter.goToStep(3);
              return;
            }
            setState(() {});
          },
          onEditMember: (index) async {
            await Navigator.of(context).push<Object?>(
              MaterialPageRoute(
                builder: (_) => MemberRegistrationPage(
                  scholarshipId: _presenter.form.id ?? '',
                  processPeriodId: widget.processPeriodId,
                  initialFamilyMembers: _presenter.form.familyMembers,
                  educationLevel: _registrationEducationLevel,
                  initialEditIndex: index, // ← passa o índice
                ),
              ),
            );
            await _presenter.reloadFamilyDataFromDraft();
            if (!mounted) return;
            setState(() {});
          },
          onDeleteMember: (index) => _onDeleteMember(index),
        );

      case 3:
        return ExpensesStep(
          key: _expensesStepKey,
          currentSubStep: _currentSubStep,
          onPrevious: _presenter.previous,
          onNext: () => _handleNext(),
          onFormChanged: () => setState(() {}),
          familyMembers: _familyMembersForExpenses(),
          initialExpenses: _presenter.form.expenses,
          propertyFinancingAmount: _calculatePropertyFinancing(),
          vehicleFinancingAmount: _calculateVehicleFinancing(),
        );

      case 4:
        return CandidateStep(
          key: _candidateStepKey,
          schools: _schools,
          processPeriodId: widget.processPeriodId,
          singleCandidate: _isHigherEducation,
          eligibleMemberIds: _requiredScholarshipCandidates()
              .map((member) => _familyMemberId(member) ?? '')
              .where((id) => id.isNotEmpty)
              .toList(),
          initialCandidates: _registeredCandidates,
          onCandidatesChanged: () async {
            _syncRegisteredCandidates();
            await _syncCandidatesToDraft();
            setState(() {});
          },
          onAddCandidate: _openCandidateAddPage,
          onDeleteCandidate: _onDeleteCandidate,
        );

      case 5:
        return _isLoadingProofs
            ? const Center(child: CircularProgressIndicator())
            : DocumentsStep(
                key: _documentsStepKey,
                groups: _buildDocumentGroups(),
                submissionDeadline: widget.submissionDeadline,
                onGroupTap: (group) => _openDocumentGroupDetail(group),
              );
      case 6:
        return DeclarationStep(
          responsibleName: sl<CurrentAccount>().name,
          year: _processYear,
          accepted: _declarationAccepted,
          onAcceptedChanged: (v) => setState(() => _declarationAccepted = v),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDocumentsStep = _currentStep == 5 || _currentStep == 6;

    return StreamBuilder<LoadingData?>(
        stream: _presenter.isLoadingStream,
        builder: (context, loadingSnapshot) {
          final isLoading =
              (loadingSnapshot.data?.isLoading ?? false) || _isNavigating;

          return Scaffold(
            appBar: AppBar(
              leading: BackButton(
                color: Colors.white,
                onPressed: _onAppBarBackPressed,
              ),
              title: Text(
                isDocumentsStep
                    ? AppI18n.current.documentsStepTitle
                    : AppI18n.current.newProcess,
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  onPressed: _confirmGoHome,
                  icon: SvgPicture.asset(
                    AppIcons.houseIcon,
                    width: 24,
                    height: 24,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: ValueListenableBuilder<int>(
                            valueListenable: _presenter.completedStepListenable,
                            builder: (context, completedStep, _) {
                              return ScholarshipStepIndicator(
                                currentStep: _currentStep,
                                completedStep: completedStep,
                              );
                            }),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _stepScrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: _buildCurrentStep(),
                        ),
                      ),
                      StreamBuilder<String?>(
                        stream: _presenter.uiErrorStream,
                        builder: (context, snapshot) {
                          if (snapshot.data != null) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                              child: EbolsaErrorBanner(message: snapshot.data!),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                      _buildReactiveStepFooter(),
                    ],
                  ),
                  if (isLoading)
                    const Positioned.fill(
                      child: ColoredBox(
                        color: Colors.black26,
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        });
  }
}
