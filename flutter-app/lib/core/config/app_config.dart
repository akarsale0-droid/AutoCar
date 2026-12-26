/// Central configuration — change ONE place to rebrand / relaunch per country.
///
/// Build-time overrides (no secrets in the app for admin; anon key is public
/// and protected by Row Level Security):
///   flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///               --dart-define=SUPABASE_ANON_KEY=eyJ...
class AppConfig {
  AppConfig._();

  // ── Branding (user placeholders → set your real values here) ──────────
  static const String appNameAr = 'متجر السيارات';
  static const String appNameEn = 'Store Car';
  static const String taglineAr = 'سيارات جديدة ومستعملة موثوقة';
  static const String taglineEn = 'Trusted new & used cars';

  // ── Target country & currencies (Syria) ───────────────────────────────
  static const String countryCode = 'SY';
  static const String countryNameAr = 'سوريا';
  static const String localCurrencyCode = 'SYP'; // الليرة السورية الجديدة
  static const String localCurrencySymbolAr = 'ل.س';
  static const String localCurrencyNameAr = 'ليرة سورية جديدة';
  static const String secondaryCurrencyCode = 'USD';
  static const String secondaryCurrencySymbol = '\$';
  /// Official Central Bank of Syria bulletin rate (buy): 1 USD = 134 SYP
  /// (new Syrian pound), bulletin dated 26 Dec 2026. Used for the dual-price
  /// USD equivalent. Update from the daily CBS bulletin (or move to the
  /// app_settings table) when the official rate changes.
  static const double usdToLocalRate = 134;
  static const String exchangeRateSourceAr =
      'سعر المصرف المركزي السوري: 1 دولار = 134 ليرة سورية جديدة (نشرة 26 كانون الأول 2026)';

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
  /// Support contacts shown in the app (Profile → الدعم والتواصل).
  static const String supportWhatsAppDisplay = '+963 957 372 006';
  static const String supportWhatsApp = '963957372006'; // international, no '+'
  static const String supportEmail = 'kenan.awad@gmail.com';
  static String get supportWhatsAppUrl =>
      'https://wa.me/$supportWhatsApp?text=${Uri.encodeComponent('مرحبًا، أحتاج إلى الدعم بخصوص تطبيق متجر السيارات')}';
  static String get supportEmailUrl =>
      'mailto:$supportEmail?subject=${Uri.encodeComponent('دعم تطبيق متجر السيارات')}';
}
