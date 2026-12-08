import '../../entities/declaration_template_entity.dart';

abstract class LoadDeclarationTemplatesUsecase {
  Future<List<DeclarationTemplateEntity>> load(String scholarshipId);
}

class LoadDeclarationTemplatesException implements Exception {
  final String message;
  const LoadDeclarationTemplatesException(this.message);
}
