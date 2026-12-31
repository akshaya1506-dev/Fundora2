enum AppLanguage {
  english('en', 'English', 'EN'),
  tamil('ta', 'தமிழ்', 'தமிழ்');

  const AppLanguage(this.code, this.displayName, this.shortLabel);
  final String code;
  final String displayName;
  final String shortLabel;
}

class AppStrings {
  const AppStrings._(this.language);

  final AppLanguage language;

  static AppStrings of(AppLanguage language) => AppStrings._(language);

  bool get isTamil => language == AppLanguage.tamil;

  String get appName => isTamil ? 'பண்டோரா (Fundora)' : 'Fundora';
  String get tagline =>
      isTamil ? 'சமூக நிதி மேலாண்மை' : 'Community Finance';
  String get settingsTitle =>
      isTamil ? 'அமைப்புகள் & இந்தியா பகுதி' : 'Settings & India Locale';
  String get settingsSubtitle => isTamil
      ? 'மொழி, இந்திய நாணயம், தேதி வடிவம் மற்றும் நேர மண்டலம்.'
      : 'Configure English / Tamil language, INR formatting, and Asia/Kolkata time.';
  String get languageLabel => isTamil ? 'பயன்பாட்டு மொழி' : 'App Language';
  String get regionalTitle =>
      isTamil ? 'இந்தியா பிராந்திய அமைப்பு' : 'India Regional Configuration';

  String navLabel(String englishKey) {
    if (!isTamil) return englishKey;
    return switch (englishKey) {
      'Dashboard' => 'டாஷ்போர்டு',
      'Community' => 'சமூகம்',
      'Funds' => 'நிதிகள்',
      'Contributions' => 'பங்களிப்புகள்',
      'Expenses' => 'செலவுகள்',
      'Analytics' => 'பகுப்பாய்வு',
      'Reports' => 'அறிக்கைகள்',
      'Notifications' => 'அறிவிப்புகள்',
      'Settings' => 'அமைப்புகள்',
      'Profile' => 'சுயவிவரம்',
      'Layouts' => 'தளவமைப்புகள்',
      'Activity History' => 'செயல்பாட்டு வரலாறு',
      _ => englishKey,
    };
  }
}
