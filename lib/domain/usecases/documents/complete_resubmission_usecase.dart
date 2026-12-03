class CompleteResubmissionParams {
  final String scholarshipId;
  final String scholarshipReviewId;

  const CompleteResubmissionParams({
    required this.scholarshipId,
    required this.scholarshipReviewId,
  });
}

abstract class CompleteResubmissionUsecase {
  Future<void> complete(CompleteResubmissionParams params);
}

class CompleteResubmissionException implements Exception {
  final String message;
  const CompleteResubmissionException(this.message);
}
