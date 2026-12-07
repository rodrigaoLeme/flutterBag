import 'proof_attachment_entity.dart';
import 'proof_review_enums.dart';

class ProofSlotSubmission {
  final String documentId;
  final bool acceptTerm;
  final ProofAttachments attachments;
  final DocumentUploadMode mode;

  const ProofSlotSubmission({
    required this.documentId,
    required this.acceptTerm,
    required this.attachments,
    this.mode = DocumentUploadMode.replace,
  });
}
