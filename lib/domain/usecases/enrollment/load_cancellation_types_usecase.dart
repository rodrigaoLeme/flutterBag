import '../../entities/cancellation_types_entity.dart';

abstract class LoadCancellationTypesUsecase {
  Future<List<CancellationTypesEntity>> load();
}

class LoadCancelationTypesException implements Exception {
  final String message;
  const LoadCancelationTypesException(this.message);
}
