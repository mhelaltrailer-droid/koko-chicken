enum AppMode { demo, live }

class AppConfig {
  static const String appName = 'Koko Chicken';
  static const String appNameAr = 'كوكو';
  static const String sloganAr = 'طازة و بس';
  static const String whatsappPhone = '201111111111';

  static AppMode? _modeOverride;

  static void setModeOverrideForTesting(AppMode? mode) {
    _modeOverride = mode;
  }

  static AppMode get mode {
    final override = _modeOverride;
    if (override != null) return override;
    const raw = String.fromEnvironment('MODE', defaultValue: 'demo');
    return raw.toLowerCase() == 'live' ? AppMode.live : AppMode.demo;
  }

  static String get apiBase {
    return const String.fromEnvironment(
      'API_BASE',
      defaultValue: 'http://localhost:4000',
    );
  }
}
