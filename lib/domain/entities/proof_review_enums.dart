enum ScholarshipProofReviewStatus {
  pendingUpload(0, 'Pendente de envio'),
  underReview(1, 'Em conferência'),
  awaitingComplement(2, 'Aguardando complemento'),
  hasIssues(3, 'Com pendências'),
  completed(4, 'Concluído');

  const ScholarshipProofReviewStatus(this.value, this.label);
  final int value;
  final String label;

  static ScholarshipProofReviewStatus? fromValue(int? value) {
    if (value == null) return null;
    try {
      return ScholarshipProofReviewStatus.values
          .firstWhere((e) => e.value == value);
    } catch (_) {
      return null;
    }
  }
}

enum DocumentInvalidReason {
  unreadable(1, 'Ilegível'),
  notMatch(2, 'Não corresponde ao previsto'),
  notSent(3, 'Não enviado'),
  corruptedFile(4, 'Corrompido (erro ao visualizar)'),
  complementaryDocument(5, 'Documento complementar');

  const DocumentInvalidReason(this.value, this.label);
  final int value;
  final String label;

  static DocumentInvalidReason? fromValue(int? value) {
    if (value == null) return null;
    try {
      return DocumentInvalidReason.values.firstWhere((e) => e.value == value);
    } catch (_) {
      return null;
    }
  }
}

enum DocumentUploadMode {
  replace(0),
  append(1);

  const DocumentUploadMode(this.value);
  final int value;

  static DocumentUploadMode? fromValue(int? value) {
    if (value == null) return null;
    try {
      return DocumentUploadMode.values.firstWhere((e) => e.value == value);
    } catch (_) {
      return null;
    }
  }
}
