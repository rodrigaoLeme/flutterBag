import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../domain/entities/proof_slot_submission.dart';
import '../../../../../domain/entities/scholarship_proof_entity.dart';
import '../../../../../domain/usecases/documents/upload_proof_document_usecase.dart';
import '../../../../../main/factories/usecases/enrollment/enrollment_usecase_factories.dart';
import '../../../../../main/i18n/app_i18n.dart';
import '../../../../../main/routes/routes.dart';
import '../../../../components/components.dart';
import '../../../../helpers/themes/themes.dart';
import '../../widgets/scholarship_step_indicator.dart';
import '../family/widgets/member_registration_sub_step_nav.dart';
import 'document_group_item.dart';
import 'document_proof_preview_page.dart';
import 'document_proof_send_page.dart';
import 'document_proof_slots_page.dart';
import 'proof_file_picker.dart';

class DocumentGroupDetailPage extends StatefulWidget {
  final List<DocumentGroupItem> groups;
  final int initialIndex;
  final DateTime? submissionDeadline;
  final Map<String, List<ScholarshipProofEntity>> proofsByGroup;
  final String scholarshipId;
  final Future<Map<String, List<ScholarshipProofEntity>>> Function() onRefresh;

  const DocumentGroupDetailPage({
    super.key,
    required this.groups,
    required this.initialIndex,
    required this.scholarshipId,
    required this.onRefresh,
    this.submissionDeadline,
    this.proofsByGroup = const {},
  });

  @override
  State<DocumentGroupDetailPage> createState() =>
      _DocumentGroupDetailPageState();
}

class _DocumentGroupDetailPageState extends State<DocumentGroupDetailPage> {
  late int _currentIndex;
  late Map<String, List<ScholarshipProofEntity>> _proofsByGroup;
  final _uploadProofDocument = makeRemoteUploadProofDocument();

  DocumentGroupItem get _currentGroup => widget.groups[_currentIndex];

  List<ScholarshipProofEntity> get _currentProofs =>
      _proofsByGroup[_currentGroup.id] ?? const <ScholarshipProofEntity>[];

  ScholarshipProofEntity? _findProof(String proofId) {
    for (final proofs in _proofsByGroup.values) {
      for (final proof in proofs) {
        if (proof.id == proofId) return proof;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.groups.length - 1);
    _proofsByGroup = Map.of(widget.proofsByGroup);
  }

  void _popToDocuments() => Navigator.of(context).pop();

  String? get _formattedDeadline {
    final deadline = widget.submissionDeadline;
    if (deadline == null) return null;

    final day = deadline.day.toString().padLeft(2, '0');
    final month = deadline.month.toString().padLeft(2, '0');
    return '$day/$month/${deadline.year}';
  }

  void _goToGroup(int index) {
    if (index < 0 || index >= widget.groups.length) return;
    setState(() => _currentIndex = index);
  }

  Future<void> _confirmGoHome() async {
    final i18n = AppI18n.current;
    final deadline = _formattedDeadline;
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

  String _appBarTitle(AppI18n i18n) {
    return switch (_currentGroup.type) {
      DocumentGroupType.candidate => i18n.candidateStepTitle,
      DocumentGroupType.member => i18n.kinshipLabel,
      DocumentGroupType.family => _currentGroup.title,
    };
  }

  Future<List<DocumentProofPreviewResult>> _pickFiles() =>
      ProofFilePicker.pick(context);

  Future<bool> _uploadSlot(
    String proofDocumentId,
    ProofSlotSubmission submission,
  ) async {
    final result = await _uploadProofDocument.upload(UploadProofDocumentParams(
      scholarshipId: widget.scholarshipId,
      proofDocumentId: proofDocumentId,
      documentId: submission.documentId,
      acceptTerm: submission.acceptTerm,
      attachments: submission.attachments,
    ));
    return result.archived;
  }

  Future<void> _refreshProofs() async {
    try {
      final updated = await widget.onRefresh();
      if (!mounted) return;
      setState(() => _proofsByGroup = updated);
    } catch (_) {}
  }

  Future<void> _onSendDocument(ScholarshipProofEntity proof) async {
    final slots = proof.scholarshipProofDocuments;
    if (slots.isEmpty) return;

    if (slots.length == 1) {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => DocumentProofSendPage(
            proof: proof,
            scholarshipId: widget.scholarshipId,
            slot: slots.first,
            onPickFiles: _pickFiles,
            onUploadSlot: _uploadSlot,
          ),
        ),
      );
    } else {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => DocumentProofSlotsPage(
            proofId: proof.id,
            scholarshipId: widget.scholarshipId,
            findProof: _findProof,
            refresh: _refreshProofs,
            onPickFiles: _pickFiles,
            onUploadSlot: _uploadSlot,
          ),
        ),
      );
    }
    if (!mounted) return;
    await _refreshProofs();
  }

  @override
  Widget build(BuildContext context) {
    final i18n = AppI18n.current;
    final canGoBack = _currentIndex > 0;
    final canGoForward = _currentIndex < widget.groups.length - 1;
    final proofs = _currentProofs;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _popToDocuments();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(
            color: Colors.white,
            onPressed: _popToDocuments,
          ),
          title: Text(_appBarTitle(i18n)),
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
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: ScholarshipStepIndicator(
                  currentStep: 5,
                  completedStep: 5,
                  onStepTap: (_) {},
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: MemberRegistrationSubStepNav(
                        navTitle: _currentGroup.title,
                        canGoBack: canGoBack,
                        canGoForward: canGoForward,
                        onBack: () => _goToGroup(_currentIndex - 1),
                        onForward: () => _goToGroup(_currentIndex + 1),
                      ),
                    ),
                    for (var i = 0; i < proofs.length; i++) ...[
                      _DocumentRequirementRow(
                        proof: proofs[i],
                        onSend: () => _onSendDocument(proofs[i]),
                      ),
                      const Divider(
                          height: 1,
                          thickness: 1,
                          indent: 16,
                          endIndent: 16,
                          color: Color(0xFFCAC4D0)),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: EbolsaButton(
                  onPressed: _popToDocuments,
                  label: i18n.documentsBackToDocumentsAction,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocumentRequirementRow extends StatelessWidget {
  final ScholarshipProofEntity proof;
  final VoidCallback onSend;

  const _DocumentRequirementRow({
    required this.proof,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final i18n = AppI18n.current;
    final isComplete = proof.isComplete;
    final needsReview = proof.needsReview;
    final showProgress = proof.totalSlots > 1 && !isComplete;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Row(
        children: [
          EbolsaCheckProofsIcons(
            needsReview: needsReview,
            isComplete: isComplete,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  proof.proofName ?? '',
                  style: AppTextStyles.bodyLarge,
                ),
                if (proof.referenceDescription != null)
                  Text(
                    proof.referenceDescription!,
                    style: AppTextStyles.bodySmall,
                  ),
                if (showProgress)
                  Text(
                    '${proof.uploadedSlots}/${proof.totalSlots}',
                    style: AppTextStyles.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          OutlinedButton(
            onPressed: onSend,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.onSurface,
              minimumSize: const Size(0, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              side: const BorderSide(color: Color(0xFFB9BDC6)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(80),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: Text(
              isComplete ? i18n.documentEditAction : i18n.documentSendAction,
              style: AppTextStyles.titleSmall.copyWith(
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
