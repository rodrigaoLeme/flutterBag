import '../../../data/http/http_client.dart';
import '../../../domain/entities/proof_document_review_entity.dart';
import '../../../domain/usecases/documents/load_proof_document_review_usecase.dart';
import '../../../main/flavors.dart';
import '../../../main/i18n/app_i18n.dart';

class RemoteLoadProofDocumentReviewUsecase
    implements LoadProofDocumentReviewUsecase {
  final HttpClient httpClient;

  const RemoteLoadProofDocumentReviewUsecase({required this.httpClient});

  @override
  Future<ProofDocumentReviewEntity?> load({
    required String scholarshipId,
    required String proofDocumentId,
  }) async {
    try {
      final response = await httpClient.request(
        url: '${Flavor.apiBaseUrl}/v1/scholarships/$scholarshipId'
            '/scholarship-proof-documents/$proofDocumentId',
        method: HttpMethod.get,
      );

      final json = Map<String, dynamic>.from(response as Map);
      final reviews = json['scholarshipProofDocumentReviews'] as List?;
      if (reviews == null || reviews.isEmpty) return null;

      return ProofDocumentReviewEntity.fromJson(
        Map<String, dynamic>.from(reviews.first as Map),
        canAppendPages: json['canAppendPages'] == true,
      );
    } on ApiException catch (e) {
      throw LoadProofDocumentReviewException(
        e.fullMessage.isNotEmpty
            ? e.fullMessage
            : AppI18n.current.errorUnexpected,
      );
    } on HttpError catch (e) {
      if (e == HttpError.noConnectivity) {
        throw LoadProofDocumentReviewException(AppI18n.current.errorNoInternet);
      }
      throw LoadProofDocumentReviewException(AppI18n.current.errorUnexpected);
    }
  }
}
