import 'dart:convert';

enum UnitSystem { metric, imperial }

enum WeightUnit { kg, lb }

enum DistanceUnit { km, mi }

enum HeightUnit { cm, inch }

enum MeasurementUnit { cm, inch }

enum TemperatureUnit { celsius, fahrenheit }

enum PrimaryGoal {
  discipline,
  fatLoss,
  strength,
  muscleGain,
  recovery,
  endurance,
  generalHealth,
  maintenance,
  custom,
}

enum SecondaryGoal {
  movement,
  sleep,
  hydration,
  nutrition,
  smokingReduction,
  appearance,
  stressManagement,
  bodyMeasurements,
  consistency,
  custom,
}

enum FitnessExperience { beginner, intermediate, advanced }

enum ActivityLevel { sedentary, lightlyActive, moderatelyActive, veryActive }

enum ExerciseEnvironment {
  noEquipment,
  homeBasic,
  homeFull,
  gym,
  outdoor,
  mixed,
}

enum ExerciseEquipment {
  none,
  bodyweight,
  resistanceBands,
  dumbbells,
  barbell,
  bench,
  pullUpBar,
  cardioEquipment,
  fullGym,
  custom,
}

enum WeekendBehavior { sameSchedule, flexible, restDays }

enum NutritionPreference {
  vegetarian,
  eggetarian,
  nonVegetarian,
  vegan,
  custom,
}

enum AppearanceModule {
  beard,
  buzzCut,
  scalp,
  skin,
  progressPhotos,
  bodyMeasurements,
  fragrance,
  oralCare,
}

enum HealthModule {
  steps,
  hydration,
  sleep,
  smoking,
  measurements,
  vitals,
  nutrition,
  workouts,
  recovery,
  healthConnect,
}

enum NotificationCategory {
  morningRoutine,
  hydration,
  workout,
  sleep,
  smokingLog,
  recovery,
  appearance,
  progressPhoto,
  measurement,
  missedTask,
}

final class ProfileValidationIssue {
  const ProfileValidationIssue({required this.field, required this.message});
  final String field;
  final String message;
  Map<String, Object?> toJson() => <String, Object?>{
    'field': field,
    'message': message,
  };
  @override
  bool operator ==(Object other) =>
      other is ProfileValidationIssue &&
      other.field == field &&
      other.message == message;
  @override
  int get hashCode => Object.hash(field, message);
}

final class ProfileValidationResult {
  const ProfileValidationResult(this.issues);
  final List<ProfileValidationIssue> issues;
  bool get isValid => issues.isEmpty;
  bool get isInvalid => issues.isNotEmpty;
}

final class UserProfile {
  UserProfile({
    this.id,
    required this.preferredName,
    this.preferredAddress,
    this.birthYear,
    this.ageRange,
    this.gender,
    this.locale = 'en',
    this.timezone = 'UTC',
    DateTime? profileCreatedAt,
    DateTime? profileUpdatedAt,
    this.unitSystem = UnitSystem.metric,
    this.weightUnit = WeightUnit.kg,
    this.distanceUnit = DistanceUnit.km,
    this.heightUnit = HeightUnit.cm,
    this.measurementUnit = MeasurementUnit.cm,
    this.temperatureUnit = TemperatureUnit.celsius,
    this.primaryGoal = PrimaryGoal.generalHealth,
    Set<SecondaryGoal> secondaryGoals = const <SecondaryGoal>{},
    this.customPrimaryGoal,
    this.height,
    this.weight,
    this.waist,
    this.bodyFatPercentage,
    this.fitnessExperience = FitnessExperience.beginner,
    this.mobilityLevel = 'normal',
    this.activityLevel = ActivityLevel.moderatelyActive,
    this.exerciseEnvironment = ExerciseEnvironment.noEquipment,
    Set<ExerciseEquipment> equipment = const <ExerciseEquipment>{
      ExerciseEquipment.bodyweight,
    },
    this.wakeTime,
    this.sleepTime,
    this.workStart,
    this.workEnd,
    this.lunchTime,
    this.preferredWorkoutTime,
    Set<int> workoutDays = const <int>{1, 2, 3, 4, 5},
    this.weekendBehavior = WeekendBehavior.flexible,
    this.quietStart = '22:00',
    this.quietEnd = '06:00',
    this.nutritionPreference = NutritionPreference.nonVegetarian,
    List<String> allergies = const <String>[],
    List<String> intolerances = const <String>[],
    List<String> dislikedFoods = const <String>[],
    List<String> religiousExclusions = const <String>[],
    List<String> customExclusions = const <String>[],
    this.smokingEnabled = false,
    this.smokingBaseline,
    this.smokingGoal,
    Set<AppearanceModule> appearanceModules = const <AppearanceModule>{},
    Set<HealthModule> healthModules = const <HealthModule>{
      HealthModule.steps,
      HealthModule.hydration,
      HealthModule.sleep,
      HealthModule.nutrition,
      HealthModule.workouts,
      HealthModule.recovery,
    },
    Set<NotificationCategory> notificationCategories =
        const <NotificationCategory>{},
    this.notificationsEnabled = false,
    this.privateLockScreenText = true,
    this.profileComplete = false,
    this.journeyStartDate,
  }) : profileCreatedAt = profileCreatedAt ?? DateTime.now().toUtc(),
       profileUpdatedAt = profileUpdatedAt ?? DateTime.now().toUtc(),
       secondaryGoals = Set.unmodifiable(secondaryGoals),
       equipment = Set.unmodifiable(equipment),
       workoutDays = Set.unmodifiable(workoutDays),
       allergies = List.unmodifiable(_clean(allergies)),
       intolerances = List.unmodifiable(_clean(intolerances)),
       dislikedFoods = List.unmodifiable(_clean(dislikedFoods)),
       religiousExclusions = List.unmodifiable(_clean(religiousExclusions)),
       customExclusions = List.unmodifiable(_clean(customExclusions)),
       appearanceModules = Set.unmodifiable(appearanceModules),
       healthModules = Set.unmodifiable(healthModules),
       notificationCategories = Set.unmodifiable(notificationCategories);

  final int? id;
  final String preferredName;
  final String? preferredAddress;
  final int? birthYear;
  final String? ageRange;
  final String? gender;
  final String locale;
  final String timezone;
  final DateTime profileCreatedAt;
  final DateTime profileUpdatedAt;
  final UnitSystem unitSystem;
  final WeightUnit weightUnit;
  final DistanceUnit distanceUnit;
  final HeightUnit heightUnit;
  final MeasurementUnit measurementUnit;
  final TemperatureUnit temperatureUnit;
  final PrimaryGoal primaryGoal;
  final Set<SecondaryGoal> secondaryGoals;
  final String? customPrimaryGoal;
  final double? height;
  final double? weight;
  final double? waist;
  final double? bodyFatPercentage;
  final FitnessExperience fitnessExperience;
  final String mobilityLevel;
  final ActivityLevel activityLevel;
  final ExerciseEnvironment exerciseEnvironment;
  final Set<ExerciseEquipment> equipment;
  final String? wakeTime;
  final String? sleepTime;
  final String? workStart;
  final String? workEnd;
  final String? lunchTime;
  final String? preferredWorkoutTime;
  final Set<int> workoutDays;
  final WeekendBehavior weekendBehavior;
  final String quietStart;
  final String quietEnd;
  final NutritionPreference nutritionPreference;
  final List<String> allergies;
  final List<String> intolerances;
  final List<String> dislikedFoods;
  final List<String> religiousExclusions;
  final List<String> customExclusions;
  final bool smokingEnabled;
  final int? smokingBaseline;
  final int? smokingGoal;
  final Set<AppearanceModule> appearanceModules;
  final Set<HealthModule> healthModules;
  final Set<NotificationCategory> notificationCategories;
  final bool notificationsEnabled;
  final bool privateLockScreenText;
  final bool profileComplete;
  final String? journeyStartDate;

  factory UserProfile.create({
    required String preferredName,
    required PrimaryGoal primaryGoal,
    UnitSystem unitSystem = UnitSystem.metric,
    String? journeyStartDate,
  }) => UserProfile(
    preferredName: preferredName.trim(),
    primaryGoal: primaryGoal,
    unitSystem: unitSystem,
    journeyStartDate: journeyStartDate,
  );
  UserProfile copyWith({
    int? id,
    String? preferredName,
    String? preferredAddress,
    int? birthYear,
    String? ageRange,
    String? gender,
    String? locale,
    String? timezone,
    DateTime? profileCreatedAt,
    DateTime? profileUpdatedAt,
    UnitSystem? unitSystem,
    WeightUnit? weightUnit,
    DistanceUnit? distanceUnit,
    HeightUnit? heightUnit,
    MeasurementUnit? measurementUnit,
    TemperatureUnit? temperatureUnit,
    PrimaryGoal? primaryGoal,
    Set<SecondaryGoal>? secondaryGoals,
    String? customPrimaryGoal,
    double? height,
    double? weight,
    double? waist,
    double? bodyFatPercentage,
    FitnessExperience? fitnessExperience,
    String? mobilityLevel,
    ActivityLevel? activityLevel,
    ExerciseEnvironment? exerciseEnvironment,
    Set<ExerciseEquipment>? equipment,
    String? wakeTime,
    String? sleepTime,
    String? workStart,
    String? workEnd,
    String? lunchTime,
    String? preferredWorkoutTime,
    Set<int>? workoutDays,
    WeekendBehavior? weekendBehavior,
    String? quietStart,
    String? quietEnd,
    NutritionPreference? nutritionPreference,
    List<String>? allergies,
    List<String>? intolerances,
    List<String>? dislikedFoods,
    List<String>? religiousExclusions,
    List<String>? customExclusions,
    bool? smokingEnabled,
    int? smokingBaseline,
    int? smokingGoal,
    Set<AppearanceModule>? appearanceModules,
    Set<HealthModule>? healthModules,
    Set<NotificationCategory>? notificationCategories,
    bool? notificationsEnabled,
    bool? privateLockScreenText,
    bool? profileComplete,
    String? journeyStartDate,
  }) => UserProfile(
    id: id ?? this.id,
    preferredName: preferredName ?? this.preferredName,
    preferredAddress: preferredAddress ?? this.preferredAddress,
    birthYear: birthYear ?? this.birthYear,
    ageRange: ageRange ?? this.ageRange,
    gender: gender ?? this.gender,
    locale: locale ?? this.locale,
    timezone: timezone ?? this.timezone,
    profileCreatedAt: profileCreatedAt ?? this.profileCreatedAt,
    profileUpdatedAt: profileUpdatedAt ?? this.profileUpdatedAt,
    unitSystem: unitSystem ?? this.unitSystem,
    weightUnit: weightUnit ?? this.weightUnit,
    distanceUnit: distanceUnit ?? this.distanceUnit,
    heightUnit: heightUnit ?? this.heightUnit,
    measurementUnit: measurementUnit ?? this.measurementUnit,
    temperatureUnit: temperatureUnit ?? this.temperatureUnit,
    primaryGoal: primaryGoal ?? this.primaryGoal,
    secondaryGoals: secondaryGoals ?? this.secondaryGoals,
    customPrimaryGoal: customPrimaryGoal ?? this.customPrimaryGoal,
    height: height ?? this.height,
    weight: weight ?? this.weight,
    waist: waist ?? this.waist,
    bodyFatPercentage: bodyFatPercentage ?? this.bodyFatPercentage,
    fitnessExperience: fitnessExperience ?? this.fitnessExperience,
    mobilityLevel: mobilityLevel ?? this.mobilityLevel,
    activityLevel: activityLevel ?? this.activityLevel,
    exerciseEnvironment: exerciseEnvironment ?? this.exerciseEnvironment,
    equipment: equipment ?? this.equipment,
    wakeTime: wakeTime ?? this.wakeTime,
    sleepTime: sleepTime ?? this.sleepTime,
    workStart: workStart ?? this.workStart,
    workEnd: workEnd ?? this.workEnd,
    lunchTime: lunchTime ?? this.lunchTime,
    preferredWorkoutTime: preferredWorkoutTime ?? this.preferredWorkoutTime,
    workoutDays: workoutDays ?? this.workoutDays,
    weekendBehavior: weekendBehavior ?? this.weekendBehavior,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
    nutritionPreference: nutritionPreference ?? this.nutritionPreference,
    allergies: allergies ?? this.allergies,
    intolerances: intolerances ?? this.intolerances,
    dislikedFoods: dislikedFoods ?? this.dislikedFoods,
    religiousExclusions: religiousExclusions ?? this.religiousExclusions,
    customExclusions: customExclusions ?? this.customExclusions,
    smokingEnabled: smokingEnabled ?? this.smokingEnabled,
    smokingBaseline: smokingBaseline ?? this.smokingBaseline,
    smokingGoal: smokingGoal ?? this.smokingGoal,
    appearanceModules: appearanceModules ?? this.appearanceModules,
    healthModules: healthModules ?? this.healthModules,
    notificationCategories:
        notificationCategories ?? this.notificationCategories,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    privateLockScreenText: privateLockScreenText ?? this.privateLockScreenText,
    profileComplete: profileComplete ?? this.profileComplete,
    journeyStartDate: journeyStartDate ?? this.journeyStartDate,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'preferredName': preferredName,
    'preferredAddress': preferredAddress,
    'birthYear': birthYear,
    'ageRange': ageRange,
    'gender': gender,
    'locale': locale,
    'timezone': timezone,
    'unitSystem': unitSystem.name,
    'weightUnit': weightUnit.name,
    'distanceUnit': distanceUnit.name,
    'heightUnit': heightUnit.name,
    'measurementUnit': measurementUnit.name,
    'temperatureUnit': temperatureUnit.name,
    'primaryGoal': primaryGoal.name,
    'secondaryGoals': secondaryGoals.map((e) => e.name).toList(),
    'customPrimaryGoal': customPrimaryGoal,
    'height': height,
    'weight': weight,
    'waist': waist,
    'bodyFatPercentage': bodyFatPercentage,
    'fitnessExperience': fitnessExperience.name,
    'mobilityLevel': mobilityLevel,
    'activityLevel': activityLevel.name,
    'exerciseEnvironment': exerciseEnvironment.name,
    'equipment': equipment.map((e) => e.name).toList(),
    'wakeTime': wakeTime,
    'sleepTime': sleepTime,
    'workStart': workStart,
    'workEnd': workEnd,
    'lunchTime': lunchTime,
    'preferredWorkoutTime': preferredWorkoutTime,
    'workoutDays': workoutDays.toList(),
    'weekendBehavior': weekendBehavior.name,
    'quietStart': quietStart,
    'quietEnd': quietEnd,
    'nutritionPreference': nutritionPreference.name,
    'allergies': allergies,
    'intolerances': intolerances,
    'dislikedFoods': dislikedFoods,
    'religiousExclusions': religiousExclusions,
    'customExclusions': customExclusions,
    'smokingEnabled': smokingEnabled,
    'smokingBaseline': smokingBaseline,
    'smokingGoal': smokingGoal,
    'appearanceModules': appearanceModules.map((e) => e.name).toList(),
    'healthModules': healthModules.map((e) => e.name).toList(),
    'notificationCategories': notificationCategories
        .map((e) => e.name)
        .toList(),
    'notificationsEnabled': notificationsEnabled,
    'privateLockScreenText': privateLockScreenText,
    'profileComplete': profileComplete,
    'journeyStartDate': journeyStartDate,
    'profileCreatedAt': profileCreatedAt.toIso8601String(),
    'profileUpdatedAt': profileUpdatedAt.toIso8601String(),
  };

  Map<String, Object?> toMap() {
    final j = toJson();
    return <String, Object?>{
      'id': id,
      'preferred_name': preferredName,
      'preferred_address': preferredAddress,
      'birth_year': birthYear,
      'age_range': ageRange,
      'gender': gender,
      'locale': locale,
      'timezone': timezone,
      'unit_system': unitSystem.name,
      'primary_goal': primaryGoal.name,
      'secondary_goals_json': jsonEncode(j['secondaryGoals']),
      'custom_primary_goal': customPrimaryGoal,
      'height_value': height,
      'height_unit': heightUnit.name,
      'weight_value': weight,
      'weight_unit': weightUnit.name,
      'waist_value': waist,
      'body_fat_percentage': bodyFatPercentage,
      'measurement_unit': measurementUnit.name,
      'fitness_experience': fitnessExperience.name,
      'mobility_level': mobilityLevel,
      'activity_level': activityLevel.name,
      'exercise_environment': exerciseEnvironment.name,
      'equipment_json': jsonEncode(j['equipment']),
      'wake_time': wakeTime,
      'sleep_time': sleepTime,
      'work_start': workStart,
      'work_end': workEnd,
      'lunch_time': lunchTime,
      'preferred_workout_time': preferredWorkoutTime,
      'workout_days_json': jsonEncode(workoutDays.toList()),
      'weekend_behavior': weekendBehavior.name,
      'quiet_start': quietStart,
      'quiet_end': quietEnd,
      'nutrition_preference': nutritionPreference.name,
      'allergies_json': jsonEncode(allergies),
      'intolerances_json': jsonEncode(intolerances),
      'disliked_foods_json': jsonEncode(dislikedFoods),
      'religious_exclusions_json': jsonEncode(religiousExclusions),
      'custom_exclusions_json': jsonEncode(customExclusions),
      'nutrition_exclusions_json': jsonEncode(<String, Object?>{
        'allergies': allergies,
        'intolerances': intolerances,
        'dislikedFoods': dislikedFoods,
        'religious': religiousExclusions,
        'custom': customExclusions,
      }),
      'smoking_enabled': smokingEnabled ? 1 : 0,
      'smoking_baseline': smokingBaseline,
      'smoking_goal': smokingGoal,
      'enabled_modules_json': jsonEncode(<String, Object?>{
        'health': healthModules.map((e) => e.name).toList(),
        'appearance': appearanceModules.map((e) => e.name).toList(),
        'notifications': notificationCategories.map((e) => e.name).toList(),
      }),
      'notification_preferences_json': jsonEncode(
        notificationPreferences.toJson(),
      ),
      'health_preferences_json': jsonEncode(health.toJson()),
      'appearance_preferences_json': jsonEncode(appearance.toJson()),
      'profile_complete': profileComplete ? 1 : 0,
      'journey_start_date': journeyStartDate,
      'temperature_unit': temperatureUnit.name,
      'distance_unit': distanceUnit.name,
      'created_at': profileCreatedAt.toIso8601String(),
      'updated_at': profileUpdatedAt.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, Object?> j) => _from(j, false);
  factory UserProfile.fromMap(Map<String, Object?> m) => _from(m, true);
  static UserProfile _from(Map<String, Object?> m, bool db) {
    Object? v(String a, String b) => m[db ? b : a] ?? m[db ? a : b];
    List<Object?> list(Object? raw) {
      if (raw is String) {
        try {
          final x = jsonDecode(raw);
          return x is List ? x : const [];
        } catch (_) {
          return const [];
        }
      }
      return raw is List ? raw : const [];
    }

    Set<T> enums<T extends Enum>(Object? raw, List<T> vals) => list(raw)
        .map(
          (x) => vals.firstWhere(
            (e) => e.name == x.toString(),
            orElse: () => vals.first,
          ),
        )
        .toSet();
    Map<String, Object?> object(Object? raw) {
      if (raw is Map) {
        return raw.map((key, value) => MapEntry(key.toString(), value));
      }
      if (raw is String) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            return decoded.map((key, value) => MapEntry(key.toString(), value));
          }
        } catch (_) {}
      }
      return <String, Object?>{};
    }

    final moduleJson = object(v('enabledModules', 'enabled_modules_json'));
    final notificationJson = object(
      v('notificationPreferences', 'notification_preferences_json'),
    );
    final healthJson = object(
      v('healthPreferences', 'health_preferences_json'),
    );
    final appearanceJson = object(
      v('appearancePreferences', 'appearance_preferences_json'),
    );
    final nutritionJson = object(
      v('nutritionPreferences', 'nutrition_exclusions_json'),
    );
    String? s(Object? x) => x?.toString();
    DateTime d(Object? x) =>
        DateTime.tryParse(x?.toString() ?? '') ?? DateTime.now().toUtc();
    return UserProfile(
      id: v('id', 'id') as int?,
      preferredName: (v('preferredName', 'preferred_name') ?? '').toString(),
      preferredAddress: s(v('preferredAddress', 'preferred_address')),
      birthYear: (v('birthYear', 'birth_year') as num?)?.toInt(),
      ageRange: s(v('ageRange', 'age_range')),
      gender: s(v('gender', 'gender')),
      locale: v('locale', 'locale')?.toString() ?? 'en',
      timezone: v('timezone', 'timezone')?.toString() ?? 'UTC',
      profileCreatedAt: d(v('profileCreatedAt', 'created_at')),
      profileUpdatedAt: d(v('profileUpdatedAt', 'updated_at')),
      unitSystem: _e(
        v('unitSystem', 'unit_system'),
        UnitSystem.values,
        UnitSystem.metric,
      ),
      weightUnit: _e(
        v('weightUnit', 'weight_unit'),
        WeightUnit.values,
        WeightUnit.kg,
      ),
      distanceUnit: _e(
        v('distanceUnit', 'distance_unit'),
        DistanceUnit.values,
        DistanceUnit.km,
      ),
      heightUnit: _e(
        v('heightUnit', 'height_unit'),
        HeightUnit.values,
        HeightUnit.cm,
      ),
      measurementUnit: _e(
        v('measurementUnit', 'measurement_unit'),
        MeasurementUnit.values,
        MeasurementUnit.cm,
      ),
      temperatureUnit: _e(
        v('temperatureUnit', 'temperature_unit'),
        TemperatureUnit.values,
        TemperatureUnit.celsius,
      ),
      primaryGoal: _e(
        v('primaryGoal', 'primary_goal'),
        PrimaryGoal.values,
        PrimaryGoal.generalHealth,
      ),
      secondaryGoals: enums(
        v('secondaryGoals', 'secondary_goals_json'),
        SecondaryGoal.values,
      ),
      customPrimaryGoal: s(v('customPrimaryGoal', 'custom_primary_goal')),
      height: (v('height', 'height_value') as num?)?.toDouble(),
      weight: (v('weight', 'weight_value') as num?)?.toDouble(),
      waist: (v('waist', 'waist_value') as num?)?.toDouble(),
      bodyFatPercentage: (v('bodyFatPercentage', 'body_fat_percentage') as num?)
          ?.toDouble(),
      fitnessExperience: _e(
        v('fitnessExperience', 'fitness_experience'),
        FitnessExperience.values,
        FitnessExperience.beginner,
      ),
      mobilityLevel:
          v('mobilityLevel', 'mobility_level')?.toString() ?? 'normal',
      activityLevel: _e(
        v('activityLevel', 'activity_level'),
        ActivityLevel.values,
        ActivityLevel.moderatelyActive,
      ),
      exerciseEnvironment: _e(
        v('exerciseEnvironment', 'exercise_environment'),
        ExerciseEnvironment.values,
        ExerciseEnvironment.noEquipment,
      ),
      equipment: enums(
        v('equipment', 'equipment_json'),
        ExerciseEquipment.values,
      ),
      wakeTime: s(v('wakeTime', 'wake_time')),
      sleepTime: s(v('sleepTime', 'sleep_time')),
      workStart: s(v('workStart', 'work_start')),
      workEnd: s(v('workEnd', 'work_end')),
      lunchTime: s(v('lunchTime', 'lunch_time')),
      preferredWorkoutTime: s(
        v('preferredWorkoutTime', 'preferred_workout_time'),
      ),
      workoutDays: list(
        v('workoutDays', 'workout_days_json'),
      ).map((x) => int.tryParse(x.toString()) ?? 0).where((x) => x > 0).toSet(),
      weekendBehavior: _e(
        v('weekendBehavior', 'weekend_behavior'),
        WeekendBehavior.values,
        WeekendBehavior.flexible,
      ),
      quietStart: v('quietStart', 'quiet_start')?.toString() ?? '22:00',
      quietEnd: v('quietEnd', 'quiet_end')?.toString() ?? '06:00',
      nutritionPreference: _e(
        v('nutritionPreference', 'nutrition_preference'),
        NutritionPreference.values,
        NutritionPreference.nonVegetarian,
      ),
      allergies: _str(
        v('allergies', 'allergies_json') ?? nutritionJson['allergies'],
      ),
      intolerances: _str(
        v('intolerances', 'intolerances_json') ?? nutritionJson['intolerances'],
      ),
      dislikedFoods: _str(
        v('dislikedFoods', 'disliked_foods_json') ??
            nutritionJson['dislikedFoods'],
      ),
      religiousExclusions: _str(
        v('religiousExclusions', 'religious_exclusions_json') ??
            nutritionJson['religious'],
      ),
      customExclusions: _str(
        v('customExclusions', 'custom_exclusions_json') ??
            nutritionJson['custom'],
      ),
      smokingEnabled: _bool(v('smokingEnabled', 'smoking_enabled')),
      smokingBaseline: (v('smokingBaseline', 'smoking_baseline') as num?)
          ?.toInt(),
      smokingGoal: (v('smokingGoal', 'smoking_goal') as num?)?.toInt(),
      appearanceModules: enums(
        v('appearanceModules', 'appearance_modules_json') ??
            appearanceJson['enabled'] ??
            moduleJson['appearance'],
        AppearanceModule.values,
      ),
      healthModules: enums(
        v('healthModules', 'health_modules_json') ??
            healthJson['enabled'] ??
            moduleJson['health'],
        HealthModule.values,
      ),
      notificationCategories: enums(
        v('notificationCategories', 'notification_categories_json') ??
            notificationJson['categories'] ??
            moduleJson['notifications'],
        NotificationCategory.values,
      ),
      notificationsEnabled: notificationJson['enabled'] == null
          ? _bool(v('notificationsEnabled', 'notifications_enabled'))
          : _bool(notificationJson['enabled']),
      privateLockScreenText: notificationJson['privateLockScreenText'] == null
          ? (v('privateLockScreenText', 'private_lock_screen_text') == null
                ? true
                : _bool(v('privateLockScreenText', 'private_lock_screen_text')))
          : _bool(notificationJson['privateLockScreenText']),
      profileComplete: _bool(v('profileComplete', 'profile_complete')),
      journeyStartDate: s(v('journeyStartDate', 'journey_start_date')),
    );
  }

  ProfileValidationResult validate() {
    final issues = <ProfileValidationIssue>[];
    void add(String field, String message) =>
        issues.add(ProfileValidationIssue(field: field, message: message));
    if (preferredName.trim().isEmpty) {
      add('preferredName', 'Preferred name is required.');
    }
    if (primaryGoal == PrimaryGoal.custom &&
        (customPrimaryGoal == null || customPrimaryGoal!.trim().isEmpty)) {
      add('customPrimaryGoal', 'Custom primary goal is required.');
    }
    if (height != null && (height! <= 0 || height! > 300)) {
      add('height', 'Height is outside supported range.');
    }
    if (weight != null && (weight! <= 0 || weight! > 500)) {
      add('weight', 'Weight is outside supported range.');
    }
    if (workoutDays.any((d) => d < 1 || d > 7)) {
      add('workoutDays', 'Workout days must be between 1 and 7.');
    }
    for (final x in <String?>[
      wakeTime,
      sleepTime,
      workStart,
      workEnd,
      lunchTime,
      preferredWorkoutTime,
      quietStart,
      quietEnd,
    ]) {
      if (x != null && !_time(x)) {
        add('schedule', 'Times must use HH:mm.');
      }
    }
    if (smokingBaseline != null && smokingBaseline! < 0) {
      add('smokingBaseline', 'Smoking baseline cannot be negative.');
    }
    if (smokingEnabled && !healthModules.contains(HealthModule.smoking)) {
      add('healthModules', 'Enable smoking module or disable tracking.');
    }
    if (notificationsEnabled && notificationCategories.isEmpty) {
      add('notificationCategories', 'Choose a reminder category.');
    }
    if (journeyStartDate == null || journeyStartDate!.isEmpty) {
      add('journeyStartDate', 'Journey start date is required.');
    }
    return ProfileValidationResult(List.unmodifiable(issues));
  }

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      jsonEncode(toJson()) == jsonEncode(other.toJson());
  @override
  int get hashCode => jsonEncode(toJson()).hashCode;
}

final class ProfileGoals {
  const ProfileGoals({
    required this.primaryGoal,
    required this.secondaryGoals,
    this.customPrimaryGoal,
  });
  final PrimaryGoal primaryGoal;
  final Set<SecondaryGoal> secondaryGoals;
  final String? customPrimaryGoal;
  Map<String, Object?> toJson() => <String, Object?>{
    'primaryGoal': primaryGoal.name,
    'secondaryGoals': secondaryGoals.map((e) => e.name).toList(),
    'customPrimaryGoal': customPrimaryGoal,
  };
}

final class ProfileSchedule {
  const ProfileSchedule({
    this.wakeTime,
    this.sleepTime,
    this.workStart,
    this.workEnd,
    this.lunchTime,
    this.preferredWorkoutTime,
    required this.workoutDays,
    required this.weekendBehavior,
    required this.quietStart,
    required this.quietEnd,
    required this.timezone,
  });
  final String? wakeTime,
      sleepTime,
      workStart,
      workEnd,
      lunchTime,
      preferredWorkoutTime;
  final Set<int> workoutDays;
  final WeekendBehavior weekendBehavior;
  final String quietStart, quietEnd, timezone;
  Map<String, Object?> toJson() => <String, Object?>{
    'wakeTime': wakeTime,
    'sleepTime': sleepTime,
    'workStart': workStart,
    'workEnd': workEnd,
    'lunchTime': lunchTime,
    'preferredWorkoutTime': preferredWorkoutTime,
    'workoutDays': workoutDays.toList(),
    'weekendBehavior': weekendBehavior.name,
    'quietStart': quietStart,
    'quietEnd': quietEnd,
    'timezone': timezone,
  };
}

final class ProfileModules {
  ProfileModules({
    required Set<HealthModule> health,
    required Set<AppearanceModule> appearance,
    required Set<NotificationCategory> notifications,
    required this.notificationsEnabled,
  }) : health = Set.unmodifiable(health),
       appearance = Set.unmodifiable(appearance),
       notifications = Set.unmodifiable(notifications);
  final Set<HealthModule> health;
  final Set<AppearanceModule> appearance;
  final Set<NotificationCategory> notifications;
  final bool notificationsEnabled;
  Map<String, Object?> toJson() => <String, Object?>{
    'health': health.map((e) => e.name).toList(),
    'appearance': appearance.map((e) => e.name).toList(),
    'notifications': notifications.map((e) => e.name).toList(),
    'notificationsEnabled': notificationsEnabled,
  };
}

final class ProfileNutritionPreferences {
  ProfileNutritionPreferences({
    required this.preference,
    required List<String> allergies,
    required List<String> intolerances,
    required List<String> dislikedFoods,
    required Set<String> exclusions,
  }) : allergies = List.unmodifiable(allergies),
       intolerances = List.unmodifiable(intolerances),
       dislikedFoods = List.unmodifiable(dislikedFoods),
       exclusions = Set.unmodifiable(exclusions);
  final NutritionPreference preference;
  final List<String> allergies, intolerances, dislikedFoods;
  final Set<String> exclusions;
  Map<String, Object?> toJson() => <String, Object?>{
    'preference': preference.name,
    'allergies': allergies,
    'intolerances': intolerances,
    'dislikedFoods': dislikedFoods,
    'exclusions': exclusions.toList(),
  };
}

final class ProfileExercisePreferences {
  ProfileExercisePreferences({
    required this.experience,
    required this.environment,
    required Set<ExerciseEquipment> equipment,
    required this.activityLevel,
    required this.mobilityLevel,
    required Set<int> workoutDays,
    this.preferredWorkoutTime,
  }) : equipment = Set.unmodifiable(equipment),
       workoutDays = Set.unmodifiable(workoutDays);
  final FitnessExperience experience;
  final ExerciseEnvironment environment;
  final Set<ExerciseEquipment> equipment;
  final ActivityLevel activityLevel;
  final String mobilityLevel;
  final Set<int> workoutDays;
  final String? preferredWorkoutTime;
  Map<String, Object?> toJson() => <String, Object?>{
    'experience': experience.name,
    'environment': environment.name,
    'equipment': equipment.map((e) => e.name).toList(),
    'activityLevel': activityLevel.name,
    'mobilityLevel': mobilityLevel,
    'workoutDays': workoutDays.toList(),
    'preferredWorkoutTime': preferredWorkoutTime,
  };
}

final class ProfileAppearancePreferences {
  ProfileAppearancePreferences({required Set<AppearanceModule> enabled})
    : enabled = Set.unmodifiable(enabled);
  final Set<AppearanceModule> enabled;
  Map<String, Object?> toJson() => <String, Object?>{
    'enabled': enabled.map((e) => e.name).toList(),
  };
}

final class ProfileNotificationPreferences {
  ProfileNotificationPreferences({
    required this.enabled,
    required Set<NotificationCategory> categories,
    required this.quietStart,
    required this.quietEnd,
    required this.privateLockScreenText,
  }) : categories = Set.unmodifiable(categories);
  final bool enabled;
  final Set<NotificationCategory> categories;
  final String quietStart, quietEnd;
  final bool privateLockScreenText;
  Map<String, Object?> toJson() => <String, Object?>{
    'enabled': enabled,
    'categories': categories.map((e) => e.name).toList(),
    'quietStart': quietStart,
    'quietEnd': quietEnd,
    'privateLockScreenText': privateLockScreenText,
  };
}

final class ProfileHealthPreferences {
  ProfileHealthPreferences({required Set<HealthModule> enabled})
    : enabled = Set.unmodifiable(enabled);
  final Set<HealthModule> enabled;
  Map<String, Object?> toJson() => <String, Object?>{
    'enabled': enabled.map((e) => e.name).toList(),
  };
}

final class ProfileCompletionStatus {
  const ProfileCompletionStatus({
    required this.profileComplete,
    required this.missingFields,
  });
  final bool profileComplete;
  final List<String> missingFields;
  bool get isPartial => !profileComplete && missingFields.isNotEmpty;
}

final class PersonalizationContext {
  PersonalizationContext({required this.profile})
    : enabledHealthModules = profile.healthModules,
      enabledAppearanceModules = profile.appearanceModules,
      enabledNotificationCategories = profile.notificationCategories;
  final UserProfile profile;
  final Set<HealthModule> enabledHealthModules;
  final Set<AppearanceModule> enabledAppearanceModules;
  final Set<NotificationCategory> enabledNotificationCategories;
  bool isHealthEnabled(HealthModule m) => enabledHealthModules.contains(m);
  bool isAppearanceEnabled(AppearanceModule m) =>
      enabledAppearanceModules.contains(m);
  bool isNotificationEnabled(NotificationCategory c) =>
      profile.notificationsEnabled && enabledNotificationCategories.contains(c);
  bool allowsEquipment(ExerciseEquipment e) =>
      profile.equipment.contains(ExerciseEquipment.fullGym) ||
      profile.equipment.contains(e);
  bool excludesFood(String food) {
    final f = food.toLowerCase();
    return <String>{
      ...profile.allergies,
      ...profile.intolerances,
      ...profile.dislikedFoods,
      ...profile.religiousExclusions,
      ...profile.customExclusions,
    }.any((x) => f.contains(x.toLowerCase()));
  }

  bool allowsAppearanceWork(String value) {
    final normalized = value.toLowerCase();
    final beardWork =
        normalized.contains('beard') ||
        normalized.contains('line-up') ||
        normalized.contains('line up');
    final buzzWork =
        normalized.contains('buzz') ||
        normalized.contains('haircut') ||
        normalized.contains('one-guard') ||
        normalized.contains('one guard');
    if (beardWork && !isAppearanceEnabled(AppearanceModule.beard)) return false;
    if (buzzWork && !isAppearanceEnabled(AppearanceModule.buzzCut)) {
      return false;
    }
    return true;
  }
}

final class PersonalizationDecision {
  const PersonalizationDecision({required this.allowed, required this.reason});
  final bool allowed;
  final String reason;
}

T _e<T extends Enum>(Object? raw, List<T> values, T fallback) =>
    values.firstWhere((x) => x.name == raw?.toString(), orElse: () => fallback);
bool _bool(Object? x) => x == true || x == 1 || x == '1' || x == 'true';
List<String> _str(Object? raw) {
  if (raw is String) {
    try {
      final x = jsonDecode(raw);
      return x is List ? x.map((e) => e.toString()).toList() : <String>[];
    } catch (_) {
      return <String>[];
    }
  }
  return raw is List ? raw.map((e) => e.toString()).toList() : <String>[];
}

List<String> _clean(List<String> x) =>
    x.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();
bool _time(String x) => RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(x);

extension UserProfileViews on UserProfile {
  ProfileGoals get goals => ProfileGoals(
    primaryGoal: primaryGoal,
    secondaryGoals: secondaryGoals,
    customPrimaryGoal: customPrimaryGoal,
  );
  ProfileSchedule get schedule => ProfileSchedule(
    wakeTime: wakeTime,
    sleepTime: sleepTime,
    workStart: workStart,
    workEnd: workEnd,
    lunchTime: lunchTime,
    preferredWorkoutTime: preferredWorkoutTime,
    workoutDays: workoutDays,
    weekendBehavior: weekendBehavior,
    quietStart: quietStart,
    quietEnd: quietEnd,
    timezone: timezone,
  );
  ProfileModules get modules => ProfileModules(
    health: healthModules,
    appearance: appearanceModules,
    notifications: notificationCategories,
    notificationsEnabled: notificationsEnabled,
  );
  ProfileNutritionPreferences get nutrition => ProfileNutritionPreferences(
    preference: nutritionPreference,
    allergies: allergies,
    intolerances: intolerances,
    dislikedFoods: dislikedFoods,
    exclusions: {...religiousExclusions, ...customExclusions},
  );
  ProfileExercisePreferences get exercise => ProfileExercisePreferences(
    experience: fitnessExperience,
    environment: exerciseEnvironment,
    equipment: equipment,
    activityLevel: activityLevel,
    mobilityLevel: mobilityLevel,
    workoutDays: workoutDays,
    preferredWorkoutTime: preferredWorkoutTime,
  );
  ProfileAppearancePreferences get appearance =>
      ProfileAppearancePreferences(enabled: appearanceModules);
  ProfileNotificationPreferences get notificationPreferences =>
      ProfileNotificationPreferences(
        enabled: notificationsEnabled,
        categories: notificationCategories,
        quietStart: quietStart,
        quietEnd: quietEnd,
        privateLockScreenText: privateLockScreenText,
      );
  ProfileHealthPreferences get health =>
      ProfileHealthPreferences(enabled: healthModules);
  ProfileCompletionStatus get completion => ProfileCompletionStatus(
    profileComplete: profileComplete,
    missingFields: <String>[
      if (preferredName.trim().isEmpty) 'preferredName',
      if (journeyStartDate == null) 'journeyStartDate',
      if (primaryGoal == PrimaryGoal.generalHealth) 'primaryGoal',
    ],
  );
}
