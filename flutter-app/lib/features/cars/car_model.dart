import 'package:freezed_annotation/freezed_annotation.dart';

part 'car_model.freezed.dart';
part 'car_model.g.dart';

/// Condition of a single body panel — drives the interactive body diagram.
enum PartState {
  original, // أصلي
  painted, // رشّ / صبغ
  putty, // معجون
  replaced, // مبدّل
}

extension PartStateAr on PartState {
  String get ar => switch (this) {
        PartState.original => 'أصلي',
        PartState.painted => 'رشّ',
        PartState.putty => 'معجون',
        PartState.replaced => 'مبدّل',
      };
  String get en => name;
}

/// Body parts shown in the diagram (keys stored in `cars.body_parts` jsonb).
class BodyParts {
  static const ids = <String>[
    'hood', 'roof', 'trunk', 'frontDoor', 'rearDoor',
    'frontFender', 'rearFender', 'frontBumper', 'rearBumper', 'mirror',
  ];
  static const labelsAr = <String, String>{
    'hood': 'غطاء المحرك', 'roof': 'السقف', 'trunk': 'الصندوق الخلفي',
    'frontDoor': 'باب أمامي', 'rearDoor': 'باب خلفي',
    'frontFender': 'رفرف أمامي', 'rearFender': 'رفرف خلفي',
    'frontBumper': 'صدام أمامي', 'rearBumper': 'صدام خلفي', 'mirror': 'مرآة',
  };
  static Map<String, PartState> allOriginal() =>
      {for (final id in ids) id: PartState.original};
  static int scorePercent(Map<String, PartState> parts) {
    if (parts.isEmpty) return 100;
    final original = parts.values.where((s) => s == PartState.original).length;
    return (original * 100 / parts.length).round();
  }
}

enum CarCondition { newCar, used }

enum AdStatus { pending, published, rejected, sold }

@freezed
class Car with _$Car {
  const factory Car({
    required String id,
    required String brandId,
    required String brandName,
    required String modelId,
    required String modelName,
    String? trim,
    required int year,
    required double price, // in local currency
    required int km,
    required CarCondition condition,
    required String fuel, // بنزين / ديزل / كهرباء / هجين
    required String transmission, // أوتوماتيك / عادي
    required String bodyType, // سيدان، SUV، ...
    required String city,
    required String color,
    String? engine,
    required List<String> images,
    String? videoUrl,
    @Default(<String, PartState>{}) Map<String, PartState> bodyParts,
    String? description,
    required String sellerId,
    required String sellerName,
    @Default(false) bool sellerVerified,
    String? sellerPhone,
    @Default(false) bool isFeatured,
    @Default(AdStatus.published) AdStatus status,
    @Default(0) int views,
    DateTime? createdAt,
  }) = _Car;

  factory Car.fromJson(Map<String, dynamic> json) => _$CarFromJson(json);
}

@freezed
class Brand with _$Brand {
  const factory Brand({
    required String id,
    required String nameAr,
    required String nameEn,
    String? logoUrl,
    @Default([]) List<String> models,
    @Default(0) int adsCount,
  }) = _Brand;
  factory Brand.fromJson(Map<String, dynamic> json) => _$BrandFromJson(json);
}
