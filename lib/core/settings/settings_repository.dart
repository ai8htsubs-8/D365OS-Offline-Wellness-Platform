import '../exceptions/result.dart';
import 'app_settings.dart';

abstract interface class SettingsRepository {
  Future<Result<AppSettings>> load();
  Future<Result<void>> save(AppSettings settings);
}

final class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([AppSettings? initialSettings])
    : _settings = initialSettings ?? AppSettings.defaults();

  AppSettings _settings;

  @override
  Future<Result<AppSettings>> load() async =>
      Result<AppSettings>.success(_settings);

  @override
  Future<Result<void>> save(AppSettings settings) async {
    _settings = settings;
    return const Result<void>.success(null);
  }
}
