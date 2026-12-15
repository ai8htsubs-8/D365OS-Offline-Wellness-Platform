enum EnvironmentType { development, production, test }

final class AppEnvironment {
  const AppEnvironment({required this.type, required this.name});

  factory AppEnvironment.production() => const AppEnvironment(
    type: EnvironmentType.production,
    name: 'production',
  );
  factory AppEnvironment.development() => const AppEnvironment(
    type: EnvironmentType.development,
    name: 'development',
  );
  factory AppEnvironment.test() =>
      const AppEnvironment(type: EnvironmentType.test, name: 'test');

  final EnvironmentType type;
  final String name;

  bool get isProduction => type == EnvironmentType.production;
}
