import 'proof_document_option_entity.dart';

class ProofDocumentEntity {
  final String id;
  final String? proofItemConfigId;
  final String? documentId;
  final String? documentName;
  final String? documentDescription;
  final String? filename;
  final bool hasFile;
  final bool? isValid;
  final bool acceptedTerm;
  final bool lastReviewInvalid;
  final bool isComplementary;
  final List<ProofDocumentOptionEntity> options;
  final bool resend;

  const ProofDocumentEntity({
    required this.id,
    this.proofItemConfigId,
    this.documentId,
    this.documentName,
    this.documentDescription,
    this.filename,
    required this.hasFile,
    this.isValid,
    required this.acceptedTerm,
    required this.lastReviewInvalid,
    required this.isComplementary,
    this.options = const [],
    this.resend = false,
  });

  bool get isComplete => hasFile;

  bool get needsReview => lastReviewInvalid;

  bool get needsResend =>
      lastReviewInvalid ||
      resend ||
      (isComplementary && (!hasFile || isValid != true));

  ProofDocumentOptionEntity? get autoSelectedOption =>
      options.length == 1 ? options.first : null;

  String displayName(String? proofName) {
    if (documentName?.isNotEmpty ?? false) return documentName!;
    if (options.length == 1 && (options.first.name?.isNotEmpty ?? false)) {
      return options.first.name!;
    }
    return proofName ?? '';
  }

  static bool _readResend(Map<String, dynamic> json) {
    final root = json['resend'];
    if (root is bool) return root;
    final reviews = json['scholarshipProofDocumentReviews'] as List?;
    if (reviews == null || reviews.isEmpty) return false;
    final first = reviews.first;
    return first is Map && first['resend'] == true;
  }

  factory ProofDocumentEntity.fromJson(Map<String, dynamic> json) =>
      ProofDocumentEntity(
        id: json['id'] as String,
        proofItemConfigId: json['proofItemConfigId'] as String?,
        documentId: json['documentId'] as String?,
        documentName: json['documentName'] as String?,
        documentDescription: json['documentDescription'] as String?,
        filename: json['filename'] as String?,
        hasFile: json['hasFile'] as bool? ?? false,
        isValid: json['isValid'] as bool?,
        acceptedTerm: json['acceptedTerm'] as bool? ?? false,
        lastReviewInvalid: json['lastReviewInvalid'] as bool? ?? false,
        isComplementary: json['isComplementary'] as bool? ?? false,
        options: (json['options'] as List?)
                ?.map((e) => ProofDocumentOptionEntity.fromJson(
                    Map<String, dynamic>.from(e as Map)))
                .toList() ??
            [],
        resend: _readResend(json),
      );
}
