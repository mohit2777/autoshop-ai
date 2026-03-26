/// Compile-time environment configuration.
/// Pass values via: flutter run --dart-define-from-file=.env
/// Or: flutter run --dart-define=SUPABASE_URL=https://...
class EnvConfig {
  // Supabase
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project.supabase.co',
  );
  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  // Google Sign-in
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );
  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue: '',
  );

  // Gemini (Main LLM)
  static const geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );
  static const geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.1-flash-lite',
  );

  // Imagen 4 (Image Generation)
  static const imagenModel = String.fromEnvironment(
    'IMAGEN_MODEL',
    defaultValue: 'imagen-4',
  );

  // Gemini Live (Voice Dialog)
  static const geminiLiveModel = String.fromEnvironment(
    'GEMINI_LIVE_MODEL',
    defaultValue: 'gemini-2.5-flash-native-audio-dialog',
  );

  // Gupshup
  static const gupshupApiKey = String.fromEnvironment(
    'GUPSHUP_API_KEY',
    defaultValue: '',
  );
  static const gupshupAppName = String.fromEnvironment(
    'GUPSHUP_APP_NAME',
    defaultValue: '',
  );

  // Razorpay
  static const razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: '',
  );
  static const razorpayKeySecret = String.fromEnvironment(
    'RAZORPAY_KEY_SECRET',
    defaultValue: '',
  );

  /// Returns true if all required keys are configured
  static bool get isConfigured =>
      supabaseAnonKey.isNotEmpty &&
      geminiApiKey.isNotEmpty;

  /// Returns list of missing keys for diagnostics
  static List<String> get missingKeys {
    final missing = <String>[];
    if (supabaseAnonKey.isEmpty) missing.add('SUPABASE_ANON_KEY');
    if (geminiApiKey.isEmpty) missing.add('GEMINI_API_KEY');
    if (gupshupApiKey.isEmpty) missing.add('GUPSHUP_API_KEY');
    if (razorpayKeyId.isEmpty) missing.add('RAZORPAY_KEY_ID');
    if (googleWebClientId.isEmpty) missing.add('GOOGLE_WEB_CLIENT_ID');
    if (googleIosClientId.isEmpty) missing.add('GOOGLE_IOS_CLIENT_ID');
    return missing;
  }
}
