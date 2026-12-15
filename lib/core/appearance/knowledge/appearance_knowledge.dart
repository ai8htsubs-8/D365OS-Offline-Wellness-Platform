import '../models/appearance_models.dart';

final class AppearanceKnowledgeBase {
  const AppearanceKnowledgeBase._();

  static const List<AppearanceCategory> categories = <AppearanceCategory>[
    AppearanceCategory.beard,
    AppearanceCategory.buzzCut,
    AppearanceCategory.scalp,
    AppearanceCategory.skin,
    AppearanceCategory.face,
    AppearanceCategory.teeth,
    AppearanceCategory.hands,
    AppearanceCategory.feet,
    AppearanceCategory.fragrance,
    AppearanceCategory.clothing,
    AppearanceCategory.confidence,
  ];

  static const List<AppearanceRoutine> routines = <AppearanceRoutine>[
    AppearanceRoutine(
      identifier: 'beard_trim',
      title: 'Beard trim',
      category: AppearanceCategory.beard,
      action: 'trim',
      frequencyDays: 3,
      scoreWeight: 1,
      description: 'Maintain beard length and remove uneven growth.',
    ),
    AppearanceRoutine(
      identifier: 'beard_line_up',
      title: 'Beard line-up',
      category: AppearanceCategory.beard,
      action: 'line_up',
      frequencyDays: 2,
      scoreWeight: 1,
      description: 'Keep cheek and neck lines clean.',
    ),
    AppearanceRoutine(
      identifier: 'beard_wash',
      title: 'Beard wash',
      category: AppearanceCategory.beard,
      action: 'wash',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Clean beard and underlying skin.',
    ),
    AppearanceRoutine(
      identifier: 'beard_oil',
      title: 'Beard oil',
      category: AppearanceCategory.beard,
      action: 'oil',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Condition beard after washing.',
    ),
    AppearanceRoutine(
      identifier: 'beard_brush',
      title: 'Beard brush',
      category: AppearanceCategory.beard,
      action: 'brush',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Brush beard into a deliberate shape.',
    ),
    AppearanceRoutine(
      identifier: 'buzz_cut_one_guard',
      title: '1-guard buzz cut',
      category: AppearanceCategory.buzzCut,
      action: 'one_guard_cut',
      frequencyDays: 14,
      scoreWeight: 2,
      description: 'Maintain the 1-guard buzz cut schedule.',
    ),
    AppearanceRoutine(
      identifier: 'buzz_cut_scalp_recovery',
      title: 'Scalp recovery',
      category: AppearanceCategory.buzzCut,
      action: 'scalp_recovery',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Protect scalp comfort after a fresh cut.',
    ),
    AppearanceRoutine(
      identifier: 'scalp_wash',
      title: 'Scalp wash',
      category: AppearanceCategory.scalp,
      action: 'wash',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Wash scalp with a simple non-medical routine.',
    ),
    AppearanceRoutine(
      identifier: 'scalp_massage',
      title: 'Scalp massage',
      category: AppearanceCategory.scalp,
      action: 'massage',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Massage scalp gently for routine care.',
    ),
    AppearanceRoutine(
      identifier: 'scalp_moisturize',
      title: 'Scalp moisturize',
      category: AppearanceCategory.scalp,
      action: 'moisturize',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Moisturize scalp when dry.',
    ),
    AppearanceRoutine(
      identifier: 'scalp_sun_protection',
      title: 'Scalp sun protection',
      category: AppearanceCategory.scalp,
      action: 'sun_protection',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Use basic sun protection for exposed scalp.',
    ),
    AppearanceRoutine(
      identifier: 'skin_face_wash',
      title: 'Face wash',
      category: AppearanceCategory.skin,
      action: 'face_wash',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Wash face with a simple daily routine.',
    ),
    AppearanceRoutine(
      identifier: 'skin_moisturizer',
      title: 'Moisturizer',
      category: AppearanceCategory.skin,
      action: 'moisturizer',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Apply moisturizer when skin care is complete.',
    ),
    AppearanceRoutine(
      identifier: 'skin_sunscreen',
      title: 'Sunscreen',
      category: AppearanceCategory.skin,
      action: 'sunscreen',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Use daily sunscreen when appropriate.',
    ),
    AppearanceRoutine(
      identifier: 'skin_night_care',
      title: 'Night care',
      category: AppearanceCategory.skin,
      action: 'night_care',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Complete evening skin care.',
    ),
    AppearanceRoutine(
      identifier: 'skin_lip_care',
      title: 'Lip care',
      category: AppearanceCategory.skin,
      action: 'lip_care',
      frequencyDays: 1,
      scoreWeight: 1,
      description: 'Maintain basic lip care.',
    ),
    AppearanceRoutine(
      identifier: 'skin_exfoliation',
      title: 'Exfoliation',
      category: AppearanceCategory.skin,
      action: 'exfoliation',
      frequencyDays: 7,
      scoreWeight: 1,
      description: 'Use a conservative exfoliation schedule.',
    ),
    AppearanceRoutine(
      identifier: 'face_check',
      title: 'Face check',
      category: AppearanceCategory.face,
      action: 'check',
      frequencyDays: 1,
      scoreWeight: 0.5,
      description: 'Check visible face presentation.',
    ),
    AppearanceRoutine(
      identifier: 'teeth_brush',
      title: 'Teeth care',
      category: AppearanceCategory.teeth,
      action: 'brush',
      frequencyDays: 1,
      scoreWeight: 0.5,
      description: 'Complete basic teeth care.',
    ),
    AppearanceRoutine(
      identifier: 'hands_clean',
      title: 'Hands clean',
      category: AppearanceCategory.hands,
      action: 'clean',
      frequencyDays: 1,
      scoreWeight: 0.5,
      description: 'Maintain hands and nails foundation.',
    ),
    AppearanceRoutine(
      identifier: 'feet_care',
      title: 'Feet care',
      category: AppearanceCategory.feet,
      action: 'care',
      frequencyDays: 1,
      scoreWeight: 0.5,
      description: 'Maintain basic feet care.',
    ),
    AppearanceRoutine(
      identifier: 'fragrance_foundation',
      title: 'Fragrance foundation',
      category: AppearanceCategory.fragrance,
      action: 'apply',
      frequencyDays: 1,
      scoreWeight: 0.5,
      description: 'Use a restrained fragrance foundation.',
    ),
    AppearanceRoutine(
      identifier: 'clothing_foundation',
      title: 'Clothing foundation',
      category: AppearanceCategory.clothing,
      action: 'foundation',
      frequencyDays: 1,
      scoreWeight: 0.5,
      description: 'Choose clean, fitting clothing foundation.',
    ),
    AppearanceRoutine(
      identifier: 'confidence_foundation',
      title: 'Confidence foundation',
      category: AppearanceCategory.confidence,
      action: 'foundation',
      frequencyDays: 1,
      scoreWeight: 0.5,
      description: 'Set posture and presentation foundation.',
    ),
  ];

  static List<AppearanceRoutine> byCategory(AppearanceCategory category) {
    return routines
        .where((routine) => routine.category == category)
        .toList(growable: false);
  }

  static AppearanceRoutine? find(AppearanceCategory category, String action) {
    for (final routine in routines) {
      if (routine.category == category && routine.action == action) {
        return routine;
      }
    }
    return null;
  }
}
