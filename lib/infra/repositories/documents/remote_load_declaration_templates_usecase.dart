import '../../../data/http/http_client.dart';
import '../../../domain/entities/declaration_template_entity.dart';
import '../../../domain/usecases/documents/load_declaration_templates_usecase.dart';
import '../../../main/flavors.dart';
import '../../../main/i18n/app_i18n.dart';

class RemoteLoadDeclarationTemplatesUsecase
    implements LoadDeclarationTemplatesUsecase {
  final HttpClient httpClient;

  const RemoteLoadDeclarationTemplatesUsecase({required this.httpClient});

  @override
  Future<List<DeclarationTemplateEntity>> load(String scholarshipId) async {
    try {
      final response = await httpClient.request(
        url: '${Flavor.apiBaseUrl}/v1/scholarships/$scholarshipId'
            '/declaration-templates',
        method: HttpMethod.get,
      );

      return _parse(response);
    } on HttpError catch (e) {
      if (e == HttpError.noConnectivity) {
        throw LoadDeclarationTemplatesException(
          AppI18n.current.errorNoInternet,
        );
      }
      throw LoadDeclarationTemplatesException(AppI18n.current.errorUnexpected);
    } on ApiException catch (e) {
      throw LoadDeclarationTemplatesException(
        e.title.isNotEmpty ? e.title : AppI18n.current.errorUnexpected,
      );
    }
  }

  List<DeclarationTemplateEntity> _parse(dynamic response) {
    final seen = <String>{};
    return _items(response)
        .map(DeclarationTemplateEntity.fromJson)
        .where((template) => template.id.isNotEmpty && seen.add(template.id))
        .toList();
  }

  List<Map<String, dynamic>> _items(dynamic response) {
    if (response is List) return _maps(response);

    if (response is Map) {
      final json = Map<String, dynamic>.from(response);
      for (final key in const [
        'declarationTemplates',
        'templates',
        r'$values',
        'items',
        'values',
        'data',
        'results',
        'value',
      ]) {
        final value = json[key];
        if (value is List) return _maps(value);
        if (value is Map) {
          final nested = _items(Map<String, dynamic>.from(value));
          if (nested.isNotEmpty) return nested;
        }
      }
    }

    return const [];
  }

  List<Map<String, dynamic>> _maps(List<dynamic> values) {
    return values
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
