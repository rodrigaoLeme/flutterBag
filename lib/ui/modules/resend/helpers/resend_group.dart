import '../../../../domain/entities/enrollment_enums.dart';
import '../../../../domain/entities/proof_document_entity.dart';
import '../../../../domain/entities/scholarship_proof_entity.dart';
import '../../../../main/i18n/app_i18n.dart';
import '../../new_request/steps/documents/document_group_item.dart';

class ResendItem {
  final ScholarshipProofEntity proof;
  final List<ProofDocumentEntity> pendingSlots;
  final int resentSlots;

  const ResendItem({
    required this.proof,
    required this.pendingSlots,
    required this.resentSlots,
  });

  bool get isResent => resentSlots >= pendingSlots.length;
  bool get hasMultipleSlots => proof.totalSlots > 1;
  String get title => proof.proofName ?? '';
}

class ResendGroup {
  final String id;
  final String title;
  final DocumentGroupType type;
  final List<ResendItem> items = [];

  ResendGroup({required this.id, required this.title, required this.type});

  int get total => items.length;
  int get resent => items.where((i) => i.isResent).length;
  bool get isComplete => total > 0 && resent >= total;
}

List<ResendGroup> buildResendGroups({
  required List<ScholarshipProofEntity> proofs,
  required Set<String> pendingSlotIds,
  required bool Function(String slotId) isResent,
}) {
  final groups = <String, ResendGroup>{};

  for (final proof in proofs) {
    final slots = proof.scholarshipProofDocuments
        .where((s) => pendingSlotIds.contains(s.id))
        .toList();
    if (slots.isEmpty) continue;

    final key = _groupKey(proof, proofs);
    final group = groups.putIfAbsent(
      key.id,
      () => ResendGroup(id: key.id, title: key.title, type: key.type),
    );
    group.items.add(
      ResendItem(
        proof: proof,
        pendingSlots: slots,
        resentSlots: slots.where((s) => isResent(s.id)).length,
      ),
    );
  }

  const order = {
    DocumentGroupType.family: 0,
    DocumentGroupType.candidate: 1,
    DocumentGroupType.member: 2,
  };
  return groups.values.toList()
    ..sort((a, b) => (order[a.type] ?? 3).compareTo(order[b.type] ?? 3));
}

({String id, String title, DocumentGroupType type}) _groupKey(
  ScholarshipProofEntity proof,
  List<ScholarshipProofEntity> allProofs,
) {
  switch (proof.proofReference) {
    case ScholarshipProofReference.familyGroup:
      return (
        id: 'family',
        title: AppI18n.current.familyInfoGroupTitle,
        type: DocumentGroupType.family,
      );

    case ScholarshipProofReference.candidate:
      return (
        id: proof.familyMemberId ?? proof.studentId ?? 'candidate',
        title: proof.contextLabel ?? proof.familyMemberName ?? 'Candidato',
        type: DocumentGroupType.candidate,
      );

    case ScholarshipProofReference.familyMember:
      final isCandidateMember = allProofs.any((p) =>
          p.proofReference == ScholarshipProofReference.candidate &&
          p.familyMemberId == proof.familyMemberId);
      if (isCandidateMember) {
        return (
          id: proof.familyMemberId ?? 'member',
          title: proof.contextLabel ?? proof.familyMemberName ?? 'Membro',
          type: DocumentGroupType.candidate,
        );
      }
      return (
        id: proof.familyMemberId ?? 'member',
        title: proof.familyMemberName ?? proof.contextLabel ?? 'Membro',
        type: DocumentGroupType.member,
      );

    default:
      return (
        id: proof.familyMemberId ?? 'family',
        title: proof.familyMemberName ?? AppI18n.current.familyInfoGroupTitle,
        type: proof.familyMemberId != null
            ? DocumentGroupType.member
            : DocumentGroupType.family,
      );
  }
}
