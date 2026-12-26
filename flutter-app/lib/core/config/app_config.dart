/// Central configuration — change ONE place to rebrand / relaunch per country.
///
/// Build-time overrides (no secrets in the app for admin; anon key is public
/// and protected by Row Level Security):
///   flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///               --dart-define=SUPABASE_ANON_KEY=eyJ...
class AppConfig {
  AppConfig._();

  // ── Branding (user placeholders → set your real values here) ──────────
  static const String appNameAr = 'أوتو ماركت';
  static const String appNameEn = 'Auto Market';
  static const String taglineAr = 'سيارات جديدة ومستعملة موثوقة';
  static const String taglineEn = 'Trusted new & used cars';

  // ── Target country & currencies ───────────────────────────────────────
  static const String countryCode = 'SA'; // e.g. SA, AE, IQ, SY, EG, JO
  static const String countryNameAr = 'السعودية';
  static const String localCurrencyCode = 'SAR'; // الريال السعودي
  static const String localCurrencySymbolAr = 'ر.س';
  static const String secondaryCurrencyCode = 'USD';
  static const String secondaryCurrencySymbol = '\$';
  /// Approx USD → local rate for dual-price display. Move to server config
  /// (app_settings table) in production.
  static const double usdToLocalRate = 3.75;

  // ── Backend (dart-define; empty = demo/mock mode, app still runs) ────
  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
  static bool get hasSupabase => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  // ── Business rules ────────────────────────────────────────────────────
  static const int maxImagesPerAd = 15;
  static const int maxCompareCars = 3;
  static const int pageSize = 20;
  static const String supportWhatsApp = ''; // e.g. 9665xxxxxxxx
  static const String supportEmail = 'support@automarket.app';
}
