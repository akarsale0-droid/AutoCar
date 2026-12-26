// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'car_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CarImpl _$$CarImplFromJson(Map<String, dynamic> json) => _$CarImpl(
      id: json['id'] as String,
      brandId: json['brandId'] as String,
      brandName: json['brandName'] as String,
      modelId: json['modelId'] as String,
      modelName: json['modelName'] as String,
      trim: json['trim'] as String?,
      year: (json['year'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
      km: (json['km'] as num).toInt(),
      condition: $enumDecode(_$CarConditionEnumMap, json['condition']),
      fuel: json['fuel'] as String,
      transmission: json['transmission'] as String,
      bodyType: json['bodyType'] as String,
      city: json['city'] as String,
      color: json['color'] as String,
      engine: json['engine'] as String?,
      images:
          (json['images'] as List<dynamic>).map((e) => e as String).toList(),
      videoUrl: json['videoUrl'] as String?,
      bodyParts: (json['bodyParts'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, $enumDecode(_$PartStateEnumMap, e)),
          ) ??
          const <String, PartState>{},
      description: json['description'] as String?,
      sellerId: json['sellerId'] as String,
      sellerName: json['sellerName'] as String,
      sellerVerified: json['sellerVerified'] as bool? ?? false,
      sellerPhone: json['sellerPhone'] as String?,
      isFeatured: json['isFeatured'] as bool? ?? false,
      status: $enumDecodeNullable(_$AdStatusEnumMap, json['status']) ??
          AdStatus.published,
      views: (json['views'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$CarImplToJson(_$CarImpl instance) => <String, dynamic>{
      'id': instance.id,
      'brandId': instance.brandId,
      'brandName': instance.brandName,
      'modelId': instance.modelId,
      'modelName': instance.modelName,
      'trim': instance.trim,
      'year': instance.year,
      'price': instance.price,
      'km': instance.km,
      'condition': _$CarConditionEnumMap[instance.condition]!,
      'fuel': instance.fuel,
      'transmission': instance.transmission,
      'bodyType': instance.bodyType,
      'city': instance.city,
      'color': instance.color,
      'engine': instance.engine,
      'images': instance.images,
      'videoUrl': instance.videoUrl,
      'bodyParts':
          instance.bodyParts.map((k, e) => MapEntry(k, _$PartStateEnumMap[e]!)),
      'description': instance.description,
      'sellerId': instance.sellerId,
      'sellerName': instance.sellerName,
      'sellerVerified': instance.sellerVerified,
      'sellerPhone': instance.sellerPhone,
      'isFeatured': instance.isFeatured,
      'status': _$AdStatusEnumMap[instance.status]!,
      'views': instance.views,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

const _$CarConditionEnumMap = {
  CarCondition.newCar: 'newCar',
  CarCondition.used: 'used',
};

const _$PartStateEnumMap = {
  PartState.original: 'original',
  PartState.painted: 'painted',
  PartState.putty: 'putty',
  PartState.replaced: 'replaced',
};

const _$AdStatusEnumMap = {
  AdStatus.pending: 'pending',
  AdStatus.published: 'published',
  AdStatus.rejected: 'rejected',
  AdStatus.sold: 'sold',
};

_$BrandImpl _$$BrandImplFromJson(Map<String, dynamic> json) => _$BrandImpl(
      id: json['id'] as String,
      nameAr: json['nameAr'] as String,
      nameEn: json['nameEn'] as String,
      logoUrl: json['logoUrl'] as String?,
      models: (json['models'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      adsCount: (json['adsCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$BrandImplToJson(_$BrandImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nameAr': instance.nameAr,
      'nameEn': instance.nameEn,
      'logoUrl': instance.logoUrl,
      'models': instance.models,
      'adsCount': instance.adsCount,
    };
