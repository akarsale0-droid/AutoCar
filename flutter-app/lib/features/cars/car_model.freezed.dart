// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'car_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Car _$CarFromJson(Map<String, dynamic> json) {
  return _Car.fromJson(json);
}

/// @nodoc
mixin _$Car {
  String get id => throw _privateConstructorUsedError;
  String get brandId => throw _privateConstructorUsedError;
  String get brandName => throw _privateConstructorUsedError;
  String get modelId => throw _privateConstructorUsedError;
  String get modelName => throw _privateConstructorUsedError;
  String? get trim => throw _privateConstructorUsedError;
  int get year => throw _privateConstructorUsedError;
  double get price => throw _privateConstructorUsedError; // in local currency
  int get km => throw _privateConstructorUsedError;
  CarCondition get condition => throw _privateConstructorUsedError;
  String get fuel =>
      throw _privateConstructorUsedError; // بنزين / ديزل / كهرباء / هجين
  String get transmission =>
      throw _privateConstructorUsedError; // أوتوماتيك / عادي
  String get bodyType => throw _privateConstructorUsedError; // سيدان، SUV، ...
  String get city => throw _privateConstructorUsedError;
  String get color => throw _privateConstructorUsedError;
  String? get engine => throw _privateConstructorUsedError;
  List<String> get images => throw _privateConstructorUsedError;
  String? get videoUrl => throw _privateConstructorUsedError;
  Map<String, PartState> get bodyParts => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String get sellerId => throw _privateConstructorUsedError;
  String get sellerName => throw _privateConstructorUsedError;
  bool get sellerVerified => throw _privateConstructorUsedError;
  String? get sellerPhone => throw _privateConstructorUsedError;
  bool get isFeatured => throw _privateConstructorUsedError;
  AdStatus get status => throw _privateConstructorUsedError;
  int get views => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this Car to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Car
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CarCopyWith<Car> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CarCopyWith<$Res> {
  factory $CarCopyWith(Car value, $Res Function(Car) then) =
      _$CarCopyWithImpl<$Res, Car>;
  @useResult
  $Res call(
      {String id,
      String brandId,
      String brandName,
      String modelId,
      String modelName,
      String? trim,
      int year,
      double price,
      int km,
      CarCondition condition,
      String fuel,
      String transmission,
      String bodyType,
      String city,
      String color,
      String? engine,
      List<String> images,
      String? videoUrl,
      Map<String, PartState> bodyParts,
      String? description,
      String sellerId,
      String sellerName,
      bool sellerVerified,
      String? sellerPhone,
      bool isFeatured,
      AdStatus status,
      int views,
      DateTime? createdAt});
}

/// @nodoc
class _$CarCopyWithImpl<$Res, $Val extends Car> implements $CarCopyWith<$Res> {
  _$CarCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Car
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? brandId = null,
    Object? brandName = null,
    Object? modelId = null,
    Object? modelName = null,
    Object? trim = freezed,
    Object? year = null,
    Object? price = null,
    Object? km = null,
    Object? condition = null,
    Object? fuel = null,
    Object? transmission = null,
    Object? bodyType = null,
    Object? city = null,
    Object? color = null,
    Object? engine = freezed,
    Object? images = null,
    Object? videoUrl = freezed,
    Object? bodyParts = null,
    Object? description = freezed,
    Object? sellerId = null,
    Object? sellerName = null,
    Object? sellerVerified = null,
    Object? sellerPhone = freezed,
    Object? isFeatured = null,
    Object? status = null,
    Object? views = null,
    Object? createdAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      brandId: null == brandId
          ? _value.brandId
          : brandId // ignore: cast_nullable_to_non_nullable
              as String,
      brandName: null == brandName
          ? _value.brandName
          : brandName // ignore: cast_nullable_to_non_nullable
              as String,
      modelId: null == modelId
          ? _value.modelId
          : modelId // ignore: cast_nullable_to_non_nullable
              as String,
      modelName: null == modelName
          ? _value.modelName
          : modelName // ignore: cast_nullable_to_non_nullable
              as String,
      trim: freezed == trim
          ? _value.trim
          : trim // ignore: cast_nullable_to_non_nullable
              as String?,
      year: null == year
          ? _value.year
          : year // ignore: cast_nullable_to_non_nullable
              as int,
      price: null == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as double,
      km: null == km
          ? _value.km
          : km // ignore: cast_nullable_to_non_nullable
              as int,
      condition: null == condition
          ? _value.condition
          : condition // ignore: cast_nullable_to_non_nullable
              as CarCondition,
      fuel: null == fuel
          ? _value.fuel
          : fuel // ignore: cast_nullable_to_non_nullable
              as String,
      transmission: null == transmission
          ? _value.transmission
          : transmission // ignore: cast_nullable_to_non_nullable
              as String,
      bodyType: null == bodyType
          ? _value.bodyType
          : bodyType // ignore: cast_nullable_to_non_nullable
              as String,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      color: null == color
          ? _value.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
      engine: freezed == engine
          ? _value.engine
          : engine // ignore: cast_nullable_to_non_nullable
              as String?,
      images: null == images
          ? _value.images
          : images // ignore: cast_nullable_to_non_nullable
              as List<String>,
      videoUrl: freezed == videoUrl
          ? _value.videoUrl
          : videoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      bodyParts: null == bodyParts
          ? _value.bodyParts
          : bodyParts // ignore: cast_nullable_to_non_nullable
              as Map<String, PartState>,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      sellerId: null == sellerId
          ? _value.sellerId
          : sellerId // ignore: cast_nullable_to_non_nullable
              as String,
      sellerName: null == sellerName
          ? _value.sellerName
          : sellerName // ignore: cast_nullable_to_non_nullable
              as String,
      sellerVerified: null == sellerVerified
          ? _value.sellerVerified
          : sellerVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      sellerPhone: freezed == sellerPhone
          ? _value.sellerPhone
          : sellerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      isFeatured: null == isFeatured
          ? _value.isFeatured
          : isFeatured // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as AdStatus,
      views: null == views
          ? _value.views
          : views // ignore: cast_nullable_to_non_nullable
              as int,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CarImplCopyWith<$Res> implements $CarCopyWith<$Res> {
  factory _$$CarImplCopyWith(_$CarImpl value, $Res Function(_$CarImpl) then) =
      __$$CarImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String brandId,
      String brandName,
      String modelId,
      String modelName,
      String? trim,
      int year,
      double price,
      int km,
      CarCondition condition,
      String fuel,
      String transmission,
      String bodyType,
      String city,
      String color,
      String? engine,
      List<String> images,
      String? videoUrl,
      Map<String, PartState> bodyParts,
      String? description,
      String sellerId,
      String sellerName,
      bool sellerVerified,
      String? sellerPhone,
      bool isFeatured,
      AdStatus status,
      int views,
      DateTime? createdAt});
}

/// @nodoc
class __$$CarImplCopyWithImpl<$Res> extends _$CarCopyWithImpl<$Res, _$CarImpl>
    implements _$$CarImplCopyWith<$Res> {
  __$$CarImplCopyWithImpl(_$CarImpl _value, $Res Function(_$CarImpl) _then)
      : super(_value, _then);

  /// Create a copy of Car
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? brandId = null,
    Object? brandName = null,
    Object? modelId = null,
    Object? modelName = null,
    Object? trim = freezed,
    Object? year = null,
    Object? price = null,
    Object? km = null,
    Object? condition = null,
    Object? fuel = null,
    Object? transmission = null,
    Object? bodyType = null,
    Object? city = null,
    Object? color = null,
    Object? engine = freezed,
    Object? images = null,
    Object? videoUrl = freezed,
    Object? bodyParts = null,
    Object? description = freezed,
    Object? sellerId = null,
    Object? sellerName = null,
    Object? sellerVerified = null,
    Object? sellerPhone = freezed,
    Object? isFeatured = null,
    Object? status = null,
    Object? views = null,
    Object? createdAt = freezed,
  }) {
    return _then(_$CarImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      brandId: null == brandId
          ? _value.brandId
          : brandId // ignore: cast_nullable_to_non_nullable
              as String,
      brandName: null == brandName
          ? _value.brandName
          : brandName // ignore: cast_nullable_to_non_nullable
              as String,
      modelId: null == modelId
          ? _value.modelId
          : modelId // ignore: cast_nullable_to_non_nullable
              as String,
      modelName: null == modelName
          ? _value.modelName
          : modelName // ignore: cast_nullable_to_non_nullable
              as String,
      trim: freezed == trim
          ? _value.trim
          : trim // ignore: cast_nullable_to_non_nullable
              as String?,
      year: null == year
          ? _value.year
          : year // ignore: cast_nullable_to_non_nullable
              as int,
      price: null == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as double,
      km: null == km
          ? _value.km
          : km // ignore: cast_nullable_to_non_nullable
              as int,
      condition: null == condition
          ? _value.condition
          : condition // ignore: cast_nullable_to_non_nullable
              as CarCondition,
      fuel: null == fuel
          ? _value.fuel
          : fuel // ignore: cast_nullable_to_non_nullable
              as String,
      transmission: null == transmission
          ? _value.transmission
          : transmission // ignore: cast_nullable_to_non_nullable
              as String,
      bodyType: null == bodyType
          ? _value.bodyType
          : bodyType // ignore: cast_nullable_to_non_nullable
              as String,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      color: null == color
          ? _value.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
      engine: freezed == engine
          ? _value.engine
          : engine // ignore: cast_nullable_to_non_nullable
              as String?,
      images: null == images
          ? _value._images
          : images // ignore: cast_nullable_to_non_nullable
              as List<String>,
      videoUrl: freezed == videoUrl
          ? _value.videoUrl
          : videoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      bodyParts: null == bodyParts
          ? _value._bodyParts
          : bodyParts // ignore: cast_nullable_to_non_nullable
              as Map<String, PartState>,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      sellerId: null == sellerId
          ? _value.sellerId
          : sellerId // ignore: cast_nullable_to_non_nullable
              as String,
      sellerName: null == sellerName
          ? _value.sellerName
          : sellerName // ignore: cast_nullable_to_non_nullable
              as String,
      sellerVerified: null == sellerVerified
          ? _value.sellerVerified
          : sellerVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      sellerPhone: freezed == sellerPhone
          ? _value.sellerPhone
          : sellerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      isFeatured: null == isFeatured
          ? _value.isFeatured
          : isFeatured // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as AdStatus,
      views: null == views
          ? _value.views
          : views // ignore: cast_nullable_to_non_nullable
              as int,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CarImpl implements _Car {
  const _$CarImpl(
      {required this.id,
      required this.brandId,
      required this.brandName,
      required this.modelId,
      required this.modelName,
      this.trim,
      required this.year,
      required this.price,
      required this.km,
      required this.condition,
      required this.fuel,
      required this.transmission,
      required this.bodyType,
      required this.city,
      required this.color,
      this.engine,
      required final List<String> images,
      this.videoUrl,
      final Map<String, PartState> bodyParts = const <String, PartState>{},
      this.description,
      required this.sellerId,
      required this.sellerName,
      this.sellerVerified = false,
      this.sellerPhone,
      this.isFeatured = false,
      this.status = AdStatus.published,
      this.views = 0,
      this.createdAt})
      : _images = images,
        _bodyParts = bodyParts;

  factory _$CarImpl.fromJson(Map<String, dynamic> json) =>
      _$$CarImplFromJson(json);

  @override
  final String id;
  @override
  final String brandId;
  @override
  final String brandName;
  @override
  final String modelId;
  @override
  final String modelName;
  @override
  final String? trim;
  @override
  final int year;
  @override
  final double price;
// in local currency
  @override
  final int km;
  @override
  final CarCondition condition;
  @override
  final String fuel;
// بنزين / ديزل / كهرباء / هجين
  @override
  final String transmission;
// أوتوماتيك / عادي
  @override
  final String bodyType;
// سيدان، SUV، ...
  @override
  final String city;
  @override
  final String color;
  @override
  final String? engine;
  final List<String> _images;
  @override
  List<String> get images {
    if (_images is EqualUnmodifiableListView) return _images;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_images);
  }

  @override
  final String? videoUrl;
  final Map<String, PartState> _bodyParts;
  @override
  @JsonKey()
  Map<String, PartState> get bodyParts {
    if (_bodyParts is EqualUnmodifiableMapView) return _bodyParts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_bodyParts);
  }

  @override
  final String? description;
  @override
  final String sellerId;
  @override
  final String sellerName;
  @override
  @JsonKey()
  final bool sellerVerified;
  @override
  final String? sellerPhone;
  @override
  @JsonKey()
  final bool isFeatured;
  @override
  @JsonKey()
  final AdStatus status;
  @override
  @JsonKey()
  final int views;
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'Car(id: $id, brandId: $brandId, brandName: $brandName, modelId: $modelId, modelName: $modelName, trim: $trim, year: $year, price: $price, km: $km, condition: $condition, fuel: $fuel, transmission: $transmission, bodyType: $bodyType, city: $city, color: $color, engine: $engine, images: $images, videoUrl: $videoUrl, bodyParts: $bodyParts, description: $description, sellerId: $sellerId, sellerName: $sellerName, sellerVerified: $sellerVerified, sellerPhone: $sellerPhone, isFeatured: $isFeatured, status: $status, views: $views, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CarImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.brandId, brandId) || other.brandId == brandId) &&
            (identical(other.brandName, brandName) ||
                other.brandName == brandName) &&
            (identical(other.modelId, modelId) || other.modelId == modelId) &&
            (identical(other.modelName, modelName) ||
                other.modelName == modelName) &&
            (identical(other.trim, trim) || other.trim == trim) &&
            (identical(other.year, year) || other.year == year) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.km, km) || other.km == km) &&
            (identical(other.condition, condition) ||
                other.condition == condition) &&
            (identical(other.fuel, fuel) || other.fuel == fuel) &&
            (identical(other.transmission, transmission) ||
                other.transmission == transmission) &&
            (identical(other.bodyType, bodyType) ||
                other.bodyType == bodyType) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.engine, engine) || other.engine == engine) &&
            const DeepCollectionEquality().equals(other._images, _images) &&
            (identical(other.videoUrl, videoUrl) ||
                other.videoUrl == videoUrl) &&
            const DeepCollectionEquality()
                .equals(other._bodyParts, _bodyParts) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.sellerId, sellerId) ||
                other.sellerId == sellerId) &&
            (identical(other.sellerName, sellerName) ||
                other.sellerName == sellerName) &&
            (identical(other.sellerVerified, sellerVerified) ||
                other.sellerVerified == sellerVerified) &&
            (identical(other.sellerPhone, sellerPhone) ||
                other.sellerPhone == sellerPhone) &&
            (identical(other.isFeatured, isFeatured) ||
                other.isFeatured == isFeatured) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.views, views) || other.views == views) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        brandId,
        brandName,
        modelId,
        modelName,
        trim,
        year,
        price,
        km,
        condition,
        fuel,
        transmission,
        bodyType,
        city,
        color,
        engine,
        const DeepCollectionEquality().hash(_images),
        videoUrl,
        const DeepCollectionEquality().hash(_bodyParts),
        description,
        sellerId,
        sellerName,
        sellerVerified,
        sellerPhone,
        isFeatured,
        status,
        views,
        createdAt
      ]);

  /// Create a copy of Car
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CarImplCopyWith<_$CarImpl> get copyWith =>
      __$$CarImplCopyWithImpl<_$CarImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CarImplToJson(
      this,
    );
  }
}

abstract class _Car implements Car {
  const factory _Car(
      {required final String id,
      required final String brandId,
      required final String brandName,
      required final String modelId,
      required final String modelName,
      final String? trim,
      required final int year,
      required final double price,
      required final int km,
      required final CarCondition condition,
      required final String fuel,
      required final String transmission,
      required final String bodyType,
      required final String city,
      required final String color,
      final String? engine,
      required final List<String> images,
      final String? videoUrl,
      final Map<String, PartState> bodyParts,
      final String? description,
      required final String sellerId,
      required final String sellerName,
      final bool sellerVerified,
      final String? sellerPhone,
      final bool isFeatured,
      final AdStatus status,
      final int views,
      final DateTime? createdAt}) = _$CarImpl;

  factory _Car.fromJson(Map<String, dynamic> json) = _$CarImpl.fromJson;

  @override
  String get id;
  @override
  String get brandId;
  @override
  String get brandName;
  @override
  String get modelId;
  @override
  String get modelName;
  @override
  String? get trim;
  @override
  int get year;
  @override
  double get price; // in local currency
  @override
  int get km;
  @override
  CarCondition get condition;
  @override
  String get fuel; // بنزين / ديزل / كهرباء / هجين
  @override
  String get transmission; // أوتوماتيك / عادي
  @override
  String get bodyType; // سيدان، SUV، ...
  @override
  String get city;
  @override
  String get color;
  @override
  String? get engine;
  @override
  List<String> get images;
  @override
  String? get videoUrl;
  @override
  Map<String, PartState> get bodyParts;
  @override
  String? get description;
  @override
  String get sellerId;
  @override
  String get sellerName;
  @override
  bool get sellerVerified;
  @override
  String? get sellerPhone;
  @override
  bool get isFeatured;
  @override
  AdStatus get status;
  @override
  int get views;
  @override
  DateTime? get createdAt;

  /// Create a copy of Car
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CarImplCopyWith<_$CarImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Brand _$BrandFromJson(Map<String, dynamic> json) {
  return _Brand.fromJson(json);
}

/// @nodoc
mixin _$Brand {
  String get id => throw _privateConstructorUsedError;
  String get nameAr => throw _privateConstructorUsedError;
  String get nameEn => throw _privateConstructorUsedError;
  String? get logoUrl => throw _privateConstructorUsedError;
  List<String> get models => throw _privateConstructorUsedError;
  int get adsCount => throw _privateConstructorUsedError;

  /// Serializes this Brand to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Brand
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BrandCopyWith<Brand> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BrandCopyWith<$Res> {
  factory $BrandCopyWith(Brand value, $Res Function(Brand) then) =
      _$BrandCopyWithImpl<$Res, Brand>;
  @useResult
  $Res call(
      {String id,
      String nameAr,
      String nameEn,
      String? logoUrl,
      List<String> models,
      int adsCount});
}

/// @nodoc
class _$BrandCopyWithImpl<$Res, $Val extends Brand>
    implements $BrandCopyWith<$Res> {
  _$BrandCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Brand
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? nameAr = null,
    Object? nameEn = null,
    Object? logoUrl = freezed,
    Object? models = null,
    Object? adsCount = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      nameAr: null == nameAr
          ? _value.nameAr
          : nameAr // ignore: cast_nullable_to_non_nullable
              as String,
      nameEn: null == nameEn
          ? _value.nameEn
          : nameEn // ignore: cast_nullable_to_non_nullable
              as String,
      logoUrl: freezed == logoUrl
          ? _value.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      models: null == models
          ? _value.models
          : models // ignore: cast_nullable_to_non_nullable
              as List<String>,
      adsCount: null == adsCount
          ? _value.adsCount
          : adsCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BrandImplCopyWith<$Res> implements $BrandCopyWith<$Res> {
  factory _$$BrandImplCopyWith(
          _$BrandImpl value, $Res Function(_$BrandImpl) then) =
      __$$BrandImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String nameAr,
      String nameEn,
      String? logoUrl,
      List<String> models,
      int adsCount});
}

/// @nodoc
class __$$BrandImplCopyWithImpl<$Res>
    extends _$BrandCopyWithImpl<$Res, _$BrandImpl>
    implements _$$BrandImplCopyWith<$Res> {
  __$$BrandImplCopyWithImpl(
      _$BrandImpl _value, $Res Function(_$BrandImpl) _then)
      : super(_value, _then);

  /// Create a copy of Brand
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? nameAr = null,
    Object? nameEn = null,
    Object? logoUrl = freezed,
    Object? models = null,
    Object? adsCount = null,
  }) {
    return _then(_$BrandImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      nameAr: null == nameAr
          ? _value.nameAr
          : nameAr // ignore: cast_nullable_to_non_nullable
              as String,
      nameEn: null == nameEn
          ? _value.nameEn
          : nameEn // ignore: cast_nullable_to_non_nullable
              as String,
      logoUrl: freezed == logoUrl
          ? _value.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      models: null == models
          ? _value._models
          : models // ignore: cast_nullable_to_non_nullable
              as List<String>,
      adsCount: null == adsCount
          ? _value.adsCount
          : adsCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BrandImpl implements _Brand {
  const _$BrandImpl(
      {required this.id,
      required this.nameAr,
      required this.nameEn,
      this.logoUrl,
      final List<String> models = const [],
      this.adsCount = 0})
      : _models = models;

  factory _$BrandImpl.fromJson(Map<String, dynamic> json) =>
      _$$BrandImplFromJson(json);

  @override
  final String id;
  @override
  final String nameAr;
  @override
  final String nameEn;
  @override
  final String? logoUrl;
  final List<String> _models;
  @override
  @JsonKey()
  List<String> get models {
    if (_models is EqualUnmodifiableListView) return _models;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_models);
  }

  @override
  @JsonKey()
  final int adsCount;

  @override
  String toString() {
    return 'Brand(id: $id, nameAr: $nameAr, nameEn: $nameEn, logoUrl: $logoUrl, models: $models, adsCount: $adsCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BrandImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.nameAr, nameAr) || other.nameAr == nameAr) &&
            (identical(other.nameEn, nameEn) || other.nameEn == nameEn) &&
            (identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl) &&
            const DeepCollectionEquality().equals(other._models, _models) &&
            (identical(other.adsCount, adsCount) ||
                other.adsCount == adsCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, nameAr, nameEn, logoUrl,
      const DeepCollectionEquality().hash(_models), adsCount);

  /// Create a copy of Brand
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BrandImplCopyWith<_$BrandImpl> get copyWith =>
      __$$BrandImplCopyWithImpl<_$BrandImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BrandImplToJson(
      this,
    );
  }
}

abstract class _Brand implements Brand {
  const factory _Brand(
      {required final String id,
      required final String nameAr,
      required final String nameEn,
      final String? logoUrl,
      final List<String> models,
      final int adsCount}) = _$BrandImpl;

  factory _Brand.fromJson(Map<String, dynamic> json) = _$BrandImpl.fromJson;

  @override
  String get id;
  @override
  String get nameAr;
  @override
  String get nameEn;
  @override
  String? get logoUrl;
  @override
  List<String> get models;
  @override
  int get adsCount;

  /// Create a copy of Brand
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BrandImplCopyWith<_$BrandImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
