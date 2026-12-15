import '../models/profile_models.dart';

final class ProfileValidator {
  const ProfileValidator();
  ProfileValidationResult validate(UserProfile profile) => profile.validate();
}
