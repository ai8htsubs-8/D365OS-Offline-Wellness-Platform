final class NutritionFoodPolicy {
  const NutritionFoodPolicy._();

  static const Set<String> bannedFoodNames = <String>{
    'curd',
    'yogurt',
    'yoghurt',
  };

  static const List<String> defaultAlternatives = <String>[
    'Paneer',
    'Milk',
    'Sprouts',
    'Protein Shake',
    'Boiled Vegetables',
  ];

  static bool isAllowedFoodName(String value) {
    final tokens = _tokens(value);
    return tokens.every((token) => !bannedFoodNames.contains(token));
  }

  static List<String> safeAlternativesFor(String value) {
    if (isAllowedFoodName(value)) {
      return const <String>[];
    }
    return defaultAlternatives.where(isAllowedFoodName).toList(growable: false);
  }

  static List<String> _tokens(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .split(' ')
        .where((token) => token.isNotEmpty)
        .toList(growable: false);
  }
}
