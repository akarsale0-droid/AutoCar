import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/admin/admin_repository.dart';
import '../features/cars/car_model.dart';
import 'config/app_config.dart';
import 'supabase/supabase_init.dart';

/// ── Auth ────────────────────────────────────────────────────────────────
final userNameProvider = StateProvider<String>((_) => 'عبدالله محمد');
final isAdminProvider = Provider<bool>((ref) {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  return profile?.role == ManagedUserRole.admin && profile?.isBlocked == false;
});

/// ── Catalog ─────────────────────────────────────────────────────────────
final brandsProvider = FutureProvider<List<Brand>>((ref) async {
  final client = supabaseClient;
  if (client == null) return MockData.brands;
  final rows = await client
      .from('brands')
      .select('*, models(name_ar)')
      .eq('is_active', true)
      .order('sort_order');
  return rows
      .map((r) => Brand.fromJson({
            'id': r['id'],
            'nameAr': r['name_ar'],
            'nameEn': r['name_en'] ?? '',
            'logoUrl': r['logo_url'],
            'models': [
              for (final m in (r['models'] as List? ?? []))
                if ((m as Map?)?['name_ar'] != null)
                  ((m as Map)['name_ar'] as Object).toString()
            ],
          }))
      .toList();
});

/// ── Filters (search screen state) ───────────────────────────────────────
class CarFilters {
  const CarFilters({
    this.brandId,
    this.modelId,
    this.yearMin,
    this.yearMax,
    this.priceMax,
    this.kmMax,
    this.fuel,
    this.transmission,
    this.condition,
    this.city,
    this.color,
    this.query = '',
    this.sort = 'newest',
  });
  final String? brandId, modelId, fuel, transmission, city, color, query, sort;
  final int? yearMin, yearMax;
  final double? priceMax;
  final int? kmMax;
  final CarCondition? condition;
  // Sentinel lets copyWith explicitly CLEAR a nullable filter by passing
  // null (e.g. choosing "الكل" in a dropdown). Plain `?? this.field` could
  // never clear a filter once set.
  static const Object _unset = Object();

  CarFilters copyWith({
    Object? brandId = _unset,
    Object? modelId = _unset,
    Object? yearMin = _unset,
    Object? yearMax = _unset,
    Object? priceMax = _unset,
    Object? kmMax = _unset,
    Object? fuel = _unset,
    Object? transmission = _unset,
    Object? condition = _unset,
    Object? city = _unset,
    Object? color = _unset,
    String? query,
    String? sort,
  }) =>
      CarFilters(
        brandId: identical(brandId, _unset) ? this.brandId : brandId as String?,
        modelId: identical(modelId, _unset) ? this.modelId : modelId as String?,
        yearMin: identical(yearMin, _unset) ? this.yearMin : yearMin as int?,
        yearMax: identical(yearMax, _unset) ? this.yearMax : yearMax as int?,
        priceMax:
            identical(priceMax, _unset) ? this.priceMax : priceMax as double?,
        kmMax: identical(kmMax, _unset) ? this.kmMax : kmMax as int?,
        fuel: identical(fuel, _unset) ? this.fuel : fuel as String?,
        transmission: identical(transmission, _unset)
            ? this.transmission
            : transmission as String?,
        condition: identical(condition, _unset)
            ? this.condition
            : condition as CarCondition?,
        city: identical(city, _unset) ? this.city : city as String?,
        color: identical(color, _unset) ? this.color : color as String?,
        query: query ?? this.query,
        sort: sort ?? this.sort,
      );

  // Value equality: FutureProvider.family keys providers by argument, so
  // without this every new CarFilters() instance refetches from scratch.
  @override
  bool operator ==(Object other) =>
      other is CarFilters &&
      other.brandId == brandId &&
      other.modelId == modelId &&
      other.yearMin == yearMin &&
      other.yearMax == yearMax &&
      other.priceMax == priceMax &&
      other.kmMax == kmMax &&
      other.fuel == fuel &&
      other.transmission == transmission &&
      other.condition == condition &&
      other.city == city &&
      other.color == color &&
      other.query == query &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(brandId, modelId, yearMin, yearMax, priceMax,
      kmMax, fuel, transmission, condition, city, color, query, sort);
}

final filtersProvider = StateProvider<CarFilters>((_) => const CarFilters());

const demoSellerId = 's1';
const _demoCarsKey = 'store_car_demo_my_cars_v1';

Future<List<Car>> loadDemoOwnedCars() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_demoCarsKey);
  if (saved == null) {
    return MockData.cars.where((car) => car.sellerId == demoSellerId).toList();
  }
  try {
    final decoded = jsonDecode(saved) as List<dynamic>;
    return decoded
        .whereType<Map>()
        .map((row) => Car.fromJson(Map<String, dynamic>.from(row)))
        .where((car) => car.sellerId == demoSellerId)
        .toList();
  } catch (_) {
    return MockData.cars.where((car) => car.sellerId == demoSellerId).toList();
  }
}

Future<List<Car>> loadDemoCars() async {
  final owned = await loadDemoOwnedCars();
  final otherSellers =
      MockData.cars.where((car) => car.sellerId != demoSellerId).toList();
  return [...owned, ...otherSellers];
}

/// Paginated cars query — real Supabase query with indexes on
/// (brand_id, year, price, km, city, status, created_at).
final carsProvider =
    FutureProvider.family<List<Car>, CarFilters>((ref, f) async {
  final client = supabaseClient;
  if (client == null) {
    final demoCars = await loadDemoCars();
    return demoCars.where((c) => _matches(c, f)).toList();
  }
  var q = client
      .from('cars')
      .select(
          '*, brands(name_ar), models(name_ar), profiles!cars_seller_id_fkey(display_name, is_verified)')
      .eq('status', 'published');
  if (f.brandId != null) q = q.eq('brand_id', f.brandId!);
  if (f.modelId != null) q = q.eq('model_id', f.modelId!);
  if (f.yearMin != null) q = q.gte('year', f.yearMin!);
  if (f.yearMax != null) q = q.lte('year', f.yearMax!);
  if (f.priceMax != null) q = q.lte('price', f.priceMax!);
  if (f.kmMax != null) q = q.lte('km', f.kmMax!);
  if (f.fuel != null) q = q.eq('fuel', f.fuel!);
  if (f.transmission != null) q = q.eq('transmission', f.transmission!);
  if (f.condition != null)
    q = q.eq('condition', f.condition == CarCondition.newCar ? 'new' : 'used');
  if (f.city != null) q = q.eq('city', f.city!);
  if (f.color != null) q = q.eq('color', f.color!);
  final ordered = switch (f.sort) {
    'priceAsc' => q.order('price'),
    'priceDesc' => q.order('price', ascending: false),
    'kmAsc' => q.order('km'),
    'yearDesc' => q.order('year', ascending: false),
    _ => q.order('created_at', ascending: false),
  };
  final rows = await ordered.range(0, AppConfig.pageSize - 1);
  var cars = rows.map(_carFromRow).toList();
  // Free-text search spans joined brand/model names, which PostgREST cannot
  // filter on directly — narrow the current page locally (same rule as the
  // demo-mode _matches below). Server-side text search can replace this
  // later without changing callers.
  final searchText = (f.query ?? '').trim();
  if (searchText.isNotEmpty) {
    cars = cars
        .where((c) =>
            '${c.brandName} ${c.modelName} ${c.city}'.contains(searchText))
        .toList();
  }
  return cars;
});

/// All listings owned by the signed-in seller, independent of ad status.
/// Supabase RLS is the authority; demo mode is limited to the sample seller.
final myCarsProvider = FutureProvider<List<Car>>((ref) async {
  final client = supabaseClient;
  if (client == null) return loadDemoOwnedCars();
  final user = client.auth.currentUser;
  if (user == null) return const <Car>[];
  final rows = await client
      .from('cars')
      .select(
          '*, brands(name_ar), models(name_ar), profiles!cars_seller_id_fkey(display_name, is_verified)')
      .eq('seller_id', user.id)
      .order('created_at', ascending: false);
  return rows.map(_carFromRow).toList();
});

bool _matches(Car c, CarFilters f) =>
    (f.brandId == null || c.brandId == f.brandId) &&
    (f.condition == null || c.condition == f.condition) &&
    (f.priceMax == null || c.price <= f.priceMax!) &&
    (f.kmMax == null || c.km <= f.kmMax!) &&
    (f.yearMin == null || c.year >= f.yearMin!) &&
    (f.city == null || c.city == f.city) &&
    (f.fuel == null || c.fuel == f.fuel) &&
    ((f.query ?? '').isEmpty ||
        '${c.brandName} ${c.modelName} ${c.city}'.contains(f.query ?? ''));

// Defensive row mapping: a single malformed/legacy row (null column, numeric
// price returned as int, unknown enum value in jsonb, missing join) must
// degrade to defaults instead of throwing and failing the whole list query.
// Column names/types mirror supabase/schema.sql (cars table).
Car _carFromRow(Map<String, dynamic> r) => Car(
      id: r['id']?.toString() ?? '',
      brandId: r['brand_id']?.toString() ?? '',
      brandName: (r['brands'] as Map?)?['name_ar']?.toString() ?? '',
      modelId: r['model_id']?.toString() ?? '',
      modelName: (r['models'] as Map?)?['name_ar']?.toString() ?? '',
      trim: r['trim']?.toString(),
      year: (r['year'] as num?)?.toInt() ?? 0,
      price: (r['price'] as num?)?.toDouble() ?? 0,
      km: (r['km'] as num?)?.toInt() ?? 0,
      condition:
          r['condition'] == 'new' ? CarCondition.newCar : CarCondition.used,
      fuel: r['fuel']?.toString() ?? '',
      transmission: r['transmission']?.toString() ?? '',
      bodyType: r['body_type']?.toString() ?? '',
      city: r['city']?.toString() ?? '',
      color: r['color']?.toString() ?? '',
      engine: r['engine']?.toString(),
      images: [for (final u in (r['images'] as List? ?? [])) u.toString()],
      videoUrl: r['video_url']?.toString(),
      bodyParts: {
        for (final e in ((r['body_parts'] as Map?) ?? {}).entries)
          e.key.toString(): PartState.values.asNameMap()[e.value.toString()] ??
              PartState.original
      },
      description: r['description']?.toString(),
      sellerId: r['seller_id']?.toString() ?? '',
      sellerName: (r['profiles'] as Map?)?['display_name']?.toString() ?? '',
      sellerVerified: (r['profiles'] as Map?)?['is_verified'] == true,
      sellerPhone: r['seller_phone']?.toString(),
      isFeatured: r['is_featured'] == true,
      status: AdStatus.values.asNameMap()[r['status']?.toString()] ??
          AdStatus.pending,
      views: (r['views'] as num?)?.toInt() ?? 0,
      createdAt: r['created_at'] == null
          ? null
          : DateTime.tryParse(r['created_at'].toString()),
    );

/// ── Favorites & compare ─────────────────────────────────────────────────
final favoritesProvider = StateProvider<Set<String>>((_) => {'1', '3'});
final compareProvider = StateProvider<Set<String>>((_) => {});

/// ── Mock catalog (demo mode + seed reference) ───────────────────────────
class MockData {
  static const img =
      'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=900&q=80';
  static List<Brand> get brands => const [
        Brand(
            id: 'toyota',
            nameAr: 'تويوتا',
            nameEn: 'Toyota',
            models: ['كامري', 'كورولا', 'لاندكروزر', 'راف فور']),
        Brand(
            id: 'hyundai',
            nameAr: 'هيونداي',
            nameEn: 'Hyundai',
            models: ['النترا', 'سوناتا', 'توسان']),
        Brand(
            id: 'mercedes',
            nameAr: 'مرسيدس',
            nameEn: 'Mercedes',
            models: ['C-Class', 'E-Class', 'S-Class']),
        Brand(
            id: 'bmw',
            nameAr: 'BMW',
            nameEn: 'BMW',
            models: ['3 Series', '5 Series', 'X5']),
        Brand(
            id: 'tesla',
            nameAr: 'تسلا',
            nameEn: 'Tesla',
            models: ['Model 3', 'Model Y']),
        Brand(
            id: 'nissan',
            nameAr: 'نيسان',
            nameEn: 'Nissan',
            models: ['باترول', 'التيما', 'صني']),
      ];
  static List<Car> get cars => [
        // Demo prices are in NEW Syrian pounds (1 USD = 134 SYP, CBS bulletin
        // 26 Dec 2026): $16,500 / $29,800 / $23,500 equivalents.
        Car(
            id: '1',
            brandId: 'toyota',
            brandName: 'تويوتا',
            modelId: 'camry',
            modelName: 'كامري',
            trim: 'GLE',
            year: 2023,
            price: 2211000,
            km: 12000,
            condition: CarCondition.used,
            fuel: 'بنزين',
            transmission: 'أوتوماتيك',
            bodyType: 'سيدان',
            city: 'دمشق',
            color: 'أبيض',
            engine: '2.5L',
            images: const [img],
            bodyParts: {
              ...BodyParts.allOriginal(),
              'hood': PartState.painted,
              'rearFender': PartState.putty,
              'rearBumper': PartState.replaced
            },
            description: 'كامري GLE فل كامل، صيانة وكالة.',
            sellerId: 's1',
            sellerName: 'معرض النخبة',
            sellerVerified: true,
            sellerPhone: '0957372006',
            isFeatured: true),
        Car(
            id: '2',
            brandId: 'mercedes',
            brandName: 'مرسيدس',
            modelId: 'c',
            modelName: 'C-Class',
            trim: 'C200',
            year: 2022,
            price: 3993200,
            km: 28000,
            condition: CarCondition.used,
            fuel: 'بنزين',
            transmission: 'أوتوماتيك',
            bodyType: 'سيدان',
            city: 'حلب',
            color: 'أسود',
            engine: '2.0L',
            images: const [img],
            bodyParts: BodyParts.allOriginal(),
            sellerId: 's2',
            sellerName: 'الخليج للسيارات',
            sellerVerified: true,
            isFeatured: true),
        Car(
            id: '3',
            brandId: 'tesla',
            brandName: 'تسلا',
            modelId: 'm3',
            modelName: 'Model 3',
            trim: 'Long Range',
            year: 2024,
            price: 3149000,
            km: 0,
            condition: CarCondition.newCar,
            fuel: 'كهرباء',
            transmission: 'أوتوماتيك',
            bodyType: 'سيدان',
            city: 'دمشق',
            color: 'أحمر',
            engine: 'كهربائي',
            images: const [img],
            bodyParts: BodyParts.allOriginal(),
            sellerId: 's3',
            sellerName: 'تسلا سوريا',
            sellerVerified: true,
            isFeatured: true),
      ];
}
