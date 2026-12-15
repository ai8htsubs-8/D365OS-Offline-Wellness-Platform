import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

final class PinHasher {
  PinHasher({Random? random}) : _random = random ?? Random.secure();

  factory PinHasher.deterministicForTests({int seed = 0}) {
    return PinHasher(random: Random(seed));
  }

  final Random _random;

  String generateSalt({int bytes = 24}) {
    final values = List<int>.generate(bytes, (_) => _random.nextInt(256));
    return base64UrlEncode(values);
  }

  String hashPin({required String pin, required String salt}) {
    final digest = Hmac(sha256, utf8.encode(salt)).convert(utf8.encode(pin));
    return digest.toString();
  }

  bool verifyPin({
    required String pin,
    required String salt,
    required String hash,
  }) {
    final candidate = hashPin(pin: pin, salt: salt);
    return _constantTimeEquals(candidate, hash);
  }

  bool _constantTimeEquals(String left, String right) {
    if (left.length != right.length) {
      return false;
    }
    var diff = 0;
    for (var i = 0; i < left.length; i++) {
      diff |= left.codeUnitAt(i) ^ right.codeUnitAt(i);
    }
    return diff == 0;
  }
}
