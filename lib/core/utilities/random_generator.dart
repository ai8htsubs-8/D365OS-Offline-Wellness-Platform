import 'dart:math';

final class RandomGenerator {
  RandomGenerator({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  int nextInt(int max) => _random.nextInt(max);

  bool nextBool() => _random.nextBool();
}
