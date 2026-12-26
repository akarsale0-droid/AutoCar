import 'package:intl/intl.dart';
import '../config/app_config.dart';

/// Price / mileage / date formatting, incl. dual-currency display.
class Formatters {
  Formatters._();

  static final _num = NumberFormat('#,##0');

  /// e.g. "25,000 ل.س" (new Syrian pound) — or USD when [usd] is true.
  static String price(num value, {bool usd = false, String locale = 'ar'}) {
    if (usd) return '${_num.format(value)} ${AppConfig.secondaryCurrencySymbol}';
    return '${_num.format(value)} ${AppConfig.localCurrencySymbolAr}';
  }

  /// Dual display at the CBS official rate (134 SYP/USD):
  /// "25,000 ل.س · $187".
  static String dualPrice(num localValue, {String locale = 'ar'}) {
    final usd = localValue / AppConfig.usdToLocalRate;
    return '${price(localValue, locale: locale)}  ·  ${price(usd, usd: true)}';
  }

  static String km(num value) => '${_num.format(value)} كم';
  static String number(num value) => _num.format(value);

  static String relativeDate(DateTime date, {String locale = 'ar'}) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays == 0) return locale == 'ar' ? 'اليوم' : 'Today';
    if (diff.inDays == 1) return locale == 'ar' ? 'أمس' : 'Yesterday';
    if (diff.inDays < 30) {
      return locale == 'ar' ? 'منذ ${diff.inDays} يوم' : '${diff.inDays}d ago';
    }
    if (diff.inDays < 365) {
      final m = diff.inDays ~/ 30;
      return locale == 'ar' ? 'منذ $m شهر' : '${m}mo ago';
    }
    final y = diff.inDays ~/ 365;
    return locale == 'ar' ? 'منذ $y سنة' : '${y}y ago';
  }

  /// Compact range label for filters: "50K – 100K".
  static String range(num? min, num? max, {bool money = false}) {
    String fmt(num v) => v >= 1000 ? '${(v / 1000).toStringAsFixed(0)}K' : '$v';
    if (min != null && max != null) return '${fmt(min)} – ${fmt(max)}';
    if (min != null) return '${fmt(min)}+';
    if (max != null) return '≤ ${fmt(max)}';
    return money ? 'أي سعر' : 'الكل';
  }
}
