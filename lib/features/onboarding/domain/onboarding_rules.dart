/// Onboarding and account field rules taken from the Expo screens and
/// `POST /api/user/onboarding` in `backend/server.py`.
abstract final class OnboardingRules {
  static final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? nameError(String name) {
    if (name.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? emailError(String email) {
    if (!emailPattern.hasMatch(email.trim())) return 'Enter a valid email';
    return null;
  }

  static String? passwordError(String password) {
    if (password.length < 8) return 'Password must be at least 8 characters.';
    return null;
  }

  static String? ageError(DateTime dob, {DateTime? now}) {
    final clock = now ?? DateTime.now();
    final eighteenth = DateTime(dob.year + 18, dob.month, dob.day);
    if (eighteenth.isAfter(clock)) {
      return 'You must be 18 or older to use MAXX';
    }
    return null;
  }

  static String? heightError(int cm) {
    if (cm < 100 || cm > 250) {
      return 'Height must be between 100 and 250 cm';
    }
    return null;
  }

  static String? weightError(double kg) {
    if (kg < 30 || kg > 300) return 'Weight must be between 30 and 300 kg';
    return null;
  }

  static String? sleepError(double hours) {
    if (hours < 2 || hours > 14) {
      return 'Sleep must be between 2 and 14 hours';
    }
    return null;
  }

  /// Display helpers. Stored values stay metric. The Expo stats screen
  /// multiplied an already-metric value when the unit toggle was imperial.
  static double cmToFeet(int cm) => cm / 2.54 / 12;

  static int feetToCm(double feet) => (feet * 12 * 2.54).round();

  static double kgToLb(double kg) => kg * 2.205;

  static double lbToKg(double lb) => lb / 2.205;
}

class PasswordStrength {
  const PasswordStrength(this.password);

  final String password;

  bool get longEnough => password.length >= 8;
  bool get hasUpper => password.contains(RegExp('[A-Z]'));
  bool get hasNumber => password.contains(RegExp('[0-9]'));
  bool get hasSymbol => password.contains(RegExp('[^A-Za-z0-9]'));

  int get score =>
      [longEnough, hasUpper, hasNumber, hasSymbol].where((ok) => ok).length;
}
