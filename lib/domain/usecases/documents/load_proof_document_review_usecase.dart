import '../../entities/proof_document_review_entity.dart';

abstract class LoadProofDocumentReviewUsecase {
  Future<ProofDocumentReviewEntity?> load({
    required String scholarshipId,
    required String proofDocumentId,
  });
}

class LoadProofDocumentReviewException implements Exception {
  final String message;
  const LoadProofDocumentReviewException(this.message);
}
