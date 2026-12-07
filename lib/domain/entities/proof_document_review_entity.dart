import 'proof_review_enums.dart';

class ProofDocumentReviewEntity {
  final String scholarshipReviewId;
  final DocumentInvalidReason? invalidReason;
  final String? observation;
  final bool? isValid;
  final bool resend;
  final bool canAppendPages;

  const ProofDocumentReviewEntity({
    required this.scholarshipReviewId,
    this.invalidReason,
    this.observation,
    this.isValid,
    this.resend = false,
    this.canAppendPages = false,
  });

  factory ProofDocumentReviewEntity.fromJson(
    Map<String, dynamic> json, {
    bool canAppendPages = false,
  }) =>
      ProofDocumentReviewEntity(
        scholarshipReviewId: json['scholarshipReviewId'] as String? ?? '',
        invalidReason: DocumentInvalidReason.fromValue(
            json['documentInvalidReason'] as int?),
        observation: json['observation'] as String?,
        isValid: json['isValid'] as bool?,
        resend: json['resend'] as bool? ?? false,
        canAppendPages: canAppendPages,
      );
}
