import '../exceptions/result.dart';
import 'database_service.dart';

final class DatabaseManager {
  const DatabaseManager({required this.service});

  final DatabaseService service;

  Future<Result<void>> open({required String path, int version = 1}) {
    return service.open(path: path, version: version);
  }

  Future<Result<void>> close() {
    return service.close();
  }
}
