import 'package:flutter/material.dart';

import '../../../domain/entities/proof_document_entity.dart';
import '../../../domain/entities/proof_document_review_entity.dart';
import '../../../domain/entities/proof_slot_submission.dart';
import '../../../domain/entities/scholarship_proof_entity.dart';
import '../../../domain/usecases/documents/complete_resubmission_usecase.dart';
import '../../../domain/usecases/documents/load_proof_document_review_usecase.dart';
import '../../../domain/usecases/documents/load_proofs_usecase.dart';
import '../../../domain/usecases/documents/upload_proof_document_usecase.dart';
import '../../../main/factories/usecases/enrollment/enrollment_usecase_factories.dart';
import '../../../main/i18n/app_i18n.dart';
import '../../components/components.dart';
import '../../helpers/themes/themes.dart';
import '../new_request/steps/documents/document_group_item.dart';
import '../new_request/steps/documents/document_proof_send_page.dart';
import '../new_request/steps/documents/document_proof_slots_page.dart';
import '../new_request/steps/documents/proof_file_picker.dart';
import 'helpers/resend_group.dart';
import 'resend_group_page.dart';

class ResendDocumentsPage extends StatefulWidget {
  final String scholarshipId;

  const ResendDocumentsPage({super.key, required this.scholarshipId});

  @override
  State<ResendDocumentsPage> createState() => _ResendDocumentsPageState();
}

class _ResendDocumentsPageState extends State<ResendDocumentsPage> {
  final _loadProofs = makeRemoteLoadProofs();
  final _loadReview = makeRemoteLoadProofDocumentReview();
  final _uploadProofDocument = makeRemoteUploadProofDocument();
  final _completeResubmission = makeRemoteCompleteResubmission();

  List<ScholarshipProofEntity> _proofs = [];
  Set<String> _pendingSlotIds = {};
  final Set<String> _resentSlotIds = {};
  final Map<String, String> _reviewIdBySlot = {};

  bool _isLoading = true;
  bool _isCompleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final proofs = await _loadProofs.load(widget.scholarshipId);
      final pendingIds = {
        for (final p in proofs)
          for (final s in p.slotsToResend) s.id,
      };
      final reviews = await Future.wait(pendingIds.map((id) async {
        try {
          final r = await _loadReview.load(
            scholarshipId: widget.scholarshipId,
            proofDocumentId: id,
          );
          return MapEntry<String, ProofDocumentReviewEntity?>(id, r);
        } catch (_) {
          return MapEntry<String, ProofDocumentReviewEntity?>(id, null);
        }
      }));
      if (!mounted) return;
      setState(() {
        _proofs = proofs;
        _pendingSlotIds = pendingIds;
        for (final e in reviews) {
          final r = e.value;
          if (r == null) continue;
          if (r.scholarshipReviewId.isNotEmpty) {
            _reviewIdBySlot[e.key] = r.scholarshipReviewId;
          }
          if (r.resend) _resentSlotIds.add(e.key);
        }
      });
    } on LoadProofsException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _refresh() async {
    try {
      final proofs = await _loadProofs.load(widget.scholarshipId);
      if (!mounted) return;
      setState(() => _proofs = proofs);
    } catch (_) {}
  }

  bool _isResent(String slotId) {
    if (_resentSlotIds.contains(slotId)) return true;
    for (final proof in _proofs) {
      for (final slot in proof.scholarshipProofDocuments) {
        if (slot.id != slotId) continue;
        if (slot.isComplementary) return slot.hasFile;
        return slot.resend || !slot.needsResend;
      }
    }
    return true;
  }

  List<ResendGroup> _groups() => buildResendGroups(
        proofs: _proofs,
        pendingSlotIds: _pendingSlotIds,
        isResent: _isResent,
      );

  ResendGroup? _findGroup(String id) {
    for (final group in _groups()) {
      if (group.id == id) return group;
    }
    return null;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  Future<T> _withLoader<T>(Future<T> Function() action) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
    try {
      return await action();
    } finally {
      navigator.pop();
    }
  }

  ScholarshipProofEntity? _findProof(String proofId) {
    for (final proof in _proofs) {
      if (proof.id == proofId) return proof;
    }
    return null;
  }

  Future<void> _openItem(ResendItem item) async {
    if (item.hasMultipleSlots) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => DocumentProofSlotsPage(
            proofId: item.proof.id,
            scholarshipId: widget.scholarshipId,
            findProof: _findProof,
            refresh: _refresh,
            onPickFiles: () => ProofFilePicker.pick(context),
            onUploadSlot: (slotId, submission) =>
                _uploadSlot(slotId, _reviewIdBySlot[slotId], submission),
            onOpenSlot: _openSlot,
            slotFilter: (slot) => _pendingSlotIds.contains(slot.id),
            isSlotResent: (slot) => _isResent(slot.id),
          ),
        ),
      );
    } else {
      await _openSlot(item.proof, item.pendingSlots.first);
    }
    if (!mounted) return;
    await _refresh();
  }

  Future<void> _openSlot(
    ScholarshipProofEntity proof,
    ProofDocumentEntity slot,
  ) async {
    ProofDocumentReviewEntity? review;
    try {
      review = await _withLoader(() => _loadReview.load(
            scholarshipId: widget.scholarshipId,
            proofDocumentId: slot.id,
          ));
    } on LoadProofDocumentReviewException catch (e) {
      if (mounted) _showError(e.message);
      return;
    }
    if (!mounted) return;

    final reviewId = review?.scholarshipReviewId;
    if (reviewId != null && reviewId.isNotEmpty) {
      _reviewIdBySlot[slot.id] = reviewId;
    }

    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DocumentProofSendPage(
          proof: proof,
          slot: slot,
          scholarshipId: widget.scholarshipId,
          review: review,
          onPickFiles: () => ProofFilePicker.pick(context),
          onUploadSlot: (slotId, submission) =>
              _uploadSlot(slotId, reviewId, submission),
        ),
      ),
    );
  }

  Future<bool> _uploadSlot(
    String proofDocumentId,
    String? reviewId,
    ProofSlotSubmission submission,
  ) async {
    final result = await _uploadProofDocument.upload(UploadProofDocumentParams(
      scholarshipId: widget.scholarshipId,
      proofDocumentId: proofDocumentId,
      documentId: submission.documentId,
      acceptTerm: submission.acceptTerm,
      attachments: submission.attachments,
      reviewId: reviewId,
      uploadMode: submission.mode.value,
    ));
    _resentSlotIds.add(proofDocumentId);
    return result.archived;
  }

  Future<void> _openGroup(ResendGroup group) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ResendGroupPage(
          groupId: group.id,
          findGroup: _findGroup,
          onOpenItem: _openItem,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _completeAll() async {
    final reviewIds = {
      for (final entry in _reviewIdBySlot.entries)
        if (_pendingSlotIds.contains(entry.key)) entry.value,
    };

    setState(() => _isCompleting = true);
    try {
      // TODO(backend): se só houver complementares sem revisão, `reviewIds`
      // fica vazio e nada é concluído. Confirmar o fluxo com o backend.
      for (final id in reviewIds) {
        await _completeResubmission.complete(CompleteResubmissionParams(
          scholarshipId: widget.scholarshipId,
          scholarshipReviewId: id,
        ));
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on CompleteResubmissionException catch (e) {
      if (mounted) _showError(e.message);
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final i18n = AppI18n.current;
    final groups = _groups();
    final allDone = groups.isNotEmpty && groups.every((g) => g.isComplete);

    return Scaffold(
      appBar: AppBar(
        title: Text(i18n.resendPageTitle),
        centerTitle: true,
        leading: const BackButton(color: Colors.white),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        EbolsaErrorBanner(message: _error!),
                        const SizedBox(height: 16),
                        EbolsaButton(
                          onPressed: _load,
                          label: i18n.resendRetryAction,
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                          children: [
                            Text(i18n.resendPageTitle,
                                style: AppTextStyles.titleLarge),
                            const SizedBox(height: 8),
                            Text(i18n.resendPageSubtitle,
                                style: AppTextStyles.bodyMedium),
                            const SizedBox(height: 24),
                            for (final group in groups) ...[
                              _ResendGroupCard(
                                group: group,
                                onTap: () => _openGroup(group),
                              ),
                              const SizedBox(height: 12),
                            ],
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: EbolsaButton(
                          onPressed:
                              allDone && !_isCompleting ? _completeAll : null,
                          label: i18n.resendAllAction,
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _ResendGroupCard extends StatelessWidget {
  final ResendGroup group;
  final VoidCallback onTap;

  const _ResendGroupCard({required this.group, required this.onTap});

  IconData get _icon => switch (group.type) {
        DocumentGroupType.family => Icons.home_outlined,
        DocumentGroupType.candidate => Icons.school_outlined,
        DocumentGroupType.member => Icons.person_outline,
      };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: group.isComplete
          ? AppColors.success.withValues(alpha: 0.4)
          : AppColors.warning,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(_icon, color: AppColors.onSurface),
              const SizedBox(width: 16),
              Expanded(
                child: Text(group.title, style: AppTextStyles.bodyLarge),
              ),
              Text(
                AppI18n.current
                    .documentsProgressLabel(group.resent, group.total),
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_right, color: AppColors.onSurface),
            ],
          ),
        ),
      ),
    );
  }
}
