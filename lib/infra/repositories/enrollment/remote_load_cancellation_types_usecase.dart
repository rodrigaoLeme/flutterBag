import '../../../data/http/http_client.dart';
import '../../../domain/entities/cancellation_types_entity.dart';
import '../../../domain/usecases/enrollment/load_cancellation_types_usecase.dart';
import '../../../main/flavors.dart';
import '../../../main/i18n/app_i18n.dart';

class RemoteLoadCancellationTypesUsecase
    implements LoadCancellationTypesUsecase {
  final HttpClient httpClient;

  const RemoteLoadCancellationTypesUsecase({required this.httpClient});

  @override
  Future<List<CancellationTypesEntity>> load() async {
    try {
      final response = await httpClient.request(
        url: '${Flavor.apiBaseUrl}/v1/cancellation-types',
        method: HttpMethod.get,
      );

      return (response as List)
          .map((e) => CancellationTypesEntity.fromJson(
                Map<String, dynamic>.from(e as Map),
              ))
          .toList();
    } on HttpError catch (e) {
      if (e == HttpError.noConnectivity) {
        throw LoadCancelationTypesException(AppI18n.current.errorNoInternet);
      }
      throw LoadCancelationTypesException(AppI18n.current.errorUnexpected);
    } on ApiException catch (e) {
      throw LoadCancelationTypesException(
        e.title.isNotEmpty ? e.title : AppI18n.current.errorUnexpected,
      );
    }
  }
}
