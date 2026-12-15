import '../exceptions/result.dart';

abstract interface class PermissionClient {
  Future<bool> isGranted(String permission);
  Future<bool> request(String permission);
}

final class PermissionManager {
  const PermissionManager({required this.client});

  final PermissionClient client;

  Future<Result<bool>> isGranted(String permission) async {
    return Result<bool>.success(await client.isGranted(permission));
  }

  Future<Result<bool>> request(String permission) async {
    return Result<bool>.success(await client.request(permission));
  }
}
