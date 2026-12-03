import '../../../data/http/http_client.dart';
import '../../../domain/usecases/documents/complete_resubmission_usecase.dart';
import '../../../main/flavors.dart';
import '../../../main/i18n/app_i18n.dart';

class RemoteCompleteResubmissionUsecase implements CompleteResubmissionUsecase {
  final HttpClient httpClient;

  const RemoteCompleteResubmissionUsecase({required this.httpClient});

  @override
  Future<void> complete(CompleteResubmissionParams params) async {
    try {
      await httpClient.request(
        url: '${Flavor.apiBaseUrl}/v1/scholarships/${params.scholarshipId}'
            '/scholarship-reviews/${params.scholarshipReviewId}'
            '/resubmission/complete',
        method: HttpMethod.put,
        body: const {},
      );
    } on ApiException catch (e) {
      throw CompleteResubmissionException(
        e.fullMessage.isNotEmpty
            ? e.fullMessage
            : AppI18n.current.errorUnexpected,
      );
    } on HttpError catch (e) {
      if (e == HttpError.noConnectivity) {
        throw CompleteResubmissionException(AppI18n.current.errorNoInternet);
      }
      throw CompleteResubmissionException(AppI18n.current.errorUnexpected);
    }
  }
}
