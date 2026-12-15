import 'dart:math';

final class IdGenerator {
  IdGenerator({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  String nextId({String prefix = 'id'}) {
    final timestamp = DateTime.now()
        .toUtc()
        .microsecondsSinceEpoch
        .toRadixString(36);
    final entropy = List<int>.generate(
      8,
      (_) => _random.nextInt(36),
    ).map((value) => value.toRadixString(36)).join();
    return '$prefix-$timestamp-$entropy';
  }
}
