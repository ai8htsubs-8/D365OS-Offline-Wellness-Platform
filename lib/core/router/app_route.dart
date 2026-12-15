enum AppRoute {
  splash(path: '/', routeName: 'splash', label: 'Splash'),
  onboarding(path: '/onboarding', routeName: 'onboarding', label: 'Onboarding'),
  pinSetup(path: '/pin-setup', routeName: 'pinSetup', label: 'PIN Setup'),
  pinVerification(
    path: '/pin-verify',
    routeName: 'pinVerification',
    label: 'PIN Verification',
  ),
  biometricSetup(
    path: '/biometric-setup',
    routeName: 'biometricSetup',
    label: 'Biometric Setup',
  ),
  journeyStart(
    path: '/journey-start',
    routeName: 'journeyStart',
    label: 'Journey Start',
  ),
  shell(path: '/shell', routeName: 'shell', label: 'D365OS'),
  authentication(
    path: '/auth',
    routeName: 'authentication',
    label: 'Authentication',
  ),
  dashboard(path: '/dashboard', routeName: 'dashboard', label: 'Dashboard'),
  tasks(path: '/tasks', routeName: 'tasks', label: 'Tasks'),
  workout(path: '/workout', routeName: 'workout', label: 'Workout'),
  nutrition(path: '/nutrition', routeName: 'nutrition', label: 'Nutrition'),
  water(path: '/water', routeName: 'water', label: 'Water'),
  sleep(path: '/sleep', routeName: 'sleep', label: 'Sleep'),
  measurements(
    path: '/measurements',
    routeName: 'measurements',
    label: 'Measurements',
  ),
  progress(path: '/progress', routeName: 'progress', label: 'Progress'),
  appearance(path: '/appearance', routeName: 'appearance', label: 'Appearance'),
  recovery(path: '/recovery', routeName: 'recovery', label: 'Recovery'),
  review(path: '/review', routeName: 'review', label: 'Review'),
  grooming(path: '/grooming', routeName: 'grooming', label: 'Grooming'),
  scalp(path: '/scalp', routeName: 'scalp', label: 'Scalp'),
  smoking(path: '/smoking', routeName: 'smoking', label: 'Smoking'),
  reports(path: '/reports', routeName: 'reports', label: 'Reports'),
  settings(path: '/settings', routeName: 'settings', label: 'Settings'),
  profile(path: '/profile', routeName: 'profile', label: 'Profile'),
  profileSetup(
    path: '/profile-setup',
    routeName: 'profileSetup',
    label: 'Profile setup',
  ),
  notifications(
    path: '/notifications',
    routeName: 'notifications',
    label: 'Notifications',
  ),
  healthConnectStatus(
    path: '/health-connect-status',
    routeName: 'healthConnectStatus',
    label: 'Health Connect Status',
  ),
  futureFeatures(path: '/future', routeName: 'futureFeatures', label: 'Future'),
  about(path: '/about', routeName: 'about', label: 'About'),
  backup(path: '/backup', routeName: 'backup', label: 'Backup'),
  watch(path: '/watch', routeName: 'watch', label: 'Watch'),
  unknown(path: '/unknown', routeName: 'unknown', label: 'Unknown Route');

  const AppRoute({
    required this.path,
    required this.routeName,
    required this.label,
  });

  final String path;
  final String routeName;
  final String label;
}
