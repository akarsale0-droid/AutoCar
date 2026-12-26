import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/cars/car_model.dart';
import 'config/app_config.dart';
import 'supabase/supabase_init.dart';

/// ── Auth ────────────────────────────────────────────────────────────────
final authStateProvider = StateProvider<bool>((_) => false); // logged-in?
final userNameProvider = StateProvider<String>((_) => 'عبدالله محمد');
final isAdminProvider = StateProvider<bool>((_) => false); // set from server profile only

/// ── Catalog ─────────────────────────────────────────────────────────────
final brandsProvider = FutureProvider<List<Brand>>((ref) async {
  final client = supabaseClient;
  if (client == null) return MockData.brands;
  final rows = await client.from('brands').select('*, models(name_ar)').eq('is_active', true).order('sort_order');
  return rows.map((r) => Brand.fromJson({
        'id': r['id'], 'nameAr': r['name_ar'], 'nameEn': r['name_en'] ?? '',
        'logoUrl': r['logo_url'],
        'models': [for (final m in (r['models'] as List? ?? [])) m['name_ar'].toString()],
      })).toList();
});

/// ── Filters (search screen state) ───────────────────────────────────────
class CarFilters {
  const CarFilters({
    this.brandId, this.modelId, this.yearMin, this.yearMax,
    this.priceMax, this.kmMax, this.fuel, this.transmission,
    this.condition, this.city, this.color, this.query = '', this.sort = 'newest',
  });
  final String? brandId, modelId, fuel, transmission, city, color, query, sort;
  final int? yearMin, yearMax;
  final double? priceMax;
  final int? kmMax;
  final CarCondition? condition;
  CarFilters copyWith({
    String? brandId, String? modelId, int? yearMin, int? yearMax,
    double? priceMax, int? kmMax, String? fuel, String? transmission,
    CarCondition? condition, String? city, String? color, String? query, String? sort,
  }) =>
      CarFilters(
        brandId: brandId ?? this.brandId, modelId: modelId ?? this.modelId,
        yearMin: yearMin ?? this.yearMin, yearMax: yearMax ?? this.yearMax,
        priceMax: priceMax ?? this.priceMax, kmMax: kmMax ?? this.kmMax,
        fuel: fuel ?? this.fuel, transmission: transmission ?? this.transmission,
        condition: condition ?? this.condition, city: city ?? this.city,
        color: color ?? this.color, query: query ?? this.query, sort: sort ?? this.sort,
      );
}

final filtersProvider = StateProvider<CarFilters>((_) => const CarFilters());

/// Paginated cars query — real Supabase query with indexes on
/// (brand_id, year, price, km, city, status, created_at).
final carsProvider = FutureProvider.family<List<Car>, CarFilters>((ref, f) async {
  final client = supabaseClient;
  if (client == null) return MockData.cars.where((c) => _matches(c, f)).toList();
  var q = client.from('cars').select('*, brands(name_ar), models(name_ar), profiles!cars_seller_id_fkey(display_name, is_verified)').eq('status', 'published');
  if (f.brandId != null) q = q.eq('brand_id', f.brandId!);
  if (f.modelId != null) q = q.eq('model_id', f.modelId!);
  if (f.yearMin != null) q = q.gte('year', f.yearMin!);
  if (f.yearMax != null) q = q.lte('year', f.yearMax!);
  if (f.priceMax != null) q = q.lte('price', f.priceMax!);
  if (f.kmMax != null) q = q.lte('km', f.kmMax!);
  if (f.fuel != null) q = q.eq('fuel', f.fuel!);
  if (f.transmission != null) q = q.eq('transmission', f.transmission!);
  if (f.condition != null) q = q.eq('condition', f.condition == CarCondition.newCar ? 'new' : 'used');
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
    ((f.query ?? '').isEmpty || '${c.brandName} ${c.modelName} ${c.city}'.contains(f.query ?? ''));

Car _carFromRow(Map<String, dynamic> r) => Car(
      id: r['id'].toString(),
      brandId: r['brand_id'].toString(), brandName: r['brands']?['name_ar'] ?? '',
      modelId: r['model_id'].toString(), modelName: r['models']?['name_ar'] ?? '',
      trim: r['trim'], year: r['year'] as int, price: (r['price'] as num).toDouble(),
      km: r['km'] as int,
      condition: r['condition'] == 'new' ? CarCondition.newCar : CarCondition.used,
      fuel: r['fuel'], transmission: r['transmission'], bodyType: r['body_type'],
      city: r['city'], color: r['color'], engine: r['engine'],
      images: [for (final u in (r['images'] as List? ?? [])) u.toString()],
      videoUrl: r['video_url'],
      bodyParts: {
        for (final e in ((r['body_parts'] as Map?) ?? {}).entries)
          e.key.toString(): PartState.values.byName(e.value.toString())
      },
      description: r['description'],
      sellerId: r['seller_id'].toString(),
      sellerName: r['profiles']?['display_name'] ?? '',
      sellerVerified: r['profiles']?['is_verified'] ?? false,
      sellerPhone: r['seller_phone'],
      isFeatured: r['is_featured'] ?? false,
      status: AdStatus.values.byName(r['status']),
      views: r['views'] ?? 0,
      createdAt: r['created_at'] == null ? null : DateTime.tryParse(r['created_at']),
    );

/// ── Favorites & compare ─────────────────────────────────────────────────
final favoritesProvider = StateProvider<Set<String>>((_) => {'1', '3'});
final compareProvider = StateProvider<Set<String>>((_) => {});

/// ── Mock catalog (demo mode + seed reference) ───────────────────────────
class MockData {
  static const img = 'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=900&q=80';
  static List<Brand> get brands => const [
        Brand(id: 'toyota', nameAr: 'تويوتا', nameEn: 'Toyota', models: ['كامري', 'كورولا', 'لاندكروزر', 'راف فور']),
        Brand(id: 'hyundai', nameAr: 'هيونداي', nameEn: 'Hyundai', models: ['النترا', 'سوناتا', 'توسان']),
        Brand(id: 'mercedes', nameAr: 'مرسيدس', nameEn: 'Mercedes', models: ['C-Class', 'E-Class', 'S-Class']),
        Brand(id: 'bmw', nameAr: 'BMW', nameEn: 'BMW', models: ['3 Series', '5 Series', 'X5']),
        Brand(id: 'tesla', nameAr: 'تسلا', nameEn: 'Tesla', models: ['Model 3', 'Model Y']),
        Brand(id: 'nissan', nameAr: 'نيسان', nameEn: 'Nissan', models: ['باترول', 'التيما', 'صني']),
      ];
  static List<Car> get cars => [
        // Demo prices are in NEW Syrian pounds (1 USD = 134 SYP, CBS bulletin
        // 26 Dec 2026): $16,500 / $29,800 / $23,500 equivalents.
        Car(id: '1', brandId: 'toyota', brandName: 'تويوتا', modelId: 'camry', modelName: 'كامري', trim: 'GLE', year: 2023, price: 2211000, km: 12000, condition: CarCondition.used, fuel: 'بنزين', transmission: 'أوتوماتيك', bodyType: 'سيدان', city: 'دمشق', color: 'أبيض', engine: '2.5L', images: const [img], bodyParts: {...BodyParts.allOriginal(), 'hood': PartState.painted, 'rearFender': PartState.putty, 'rearBumper': PartState.replaced}, description: 'كامري GLE فل كامل، صيانة وكالة.', sellerId: 's1', sellerName: 'معرض النخبة', sellerVerified: true, sellerPhone: '0957372006', isFeatured: true),
        Car(id: '2', brandId: 'mercedes', brandName: 'مرسيدس', modelId: 'c', modelName: 'C-Class', trim: 'C200', year: 2022, price: 3993200, km: 28000, condition: CarCondition.used, fuel: 'بنزين', transmission: 'أوتوماتيك', bodyType: 'سيدان', city: 'حلب', color: 'أسود', engine: '2.0L', images: const [img], bodyParts: BodyParts.allOriginal(), sellerId: 's2', sellerName: 'الخليج للسيارات', sellerVerified: true, isFeatured: true),
        Car(id: '3', brandId: 'tesla', brandName: 'تسلا', modelId: 'm3', modelName: 'Model 3', trim: 'Long Range', year: 2024, price: 3149000, km: 0, condition: CarCondition.newCar, fuel: 'كهرباء', transmission: 'أوتوماتيك', bodyType: 'سيدان', city: 'دمشق', color: 'أحمر', engine: 'كهربائي', images: const [img], bodyParts: BodyParts.allOriginal(), sellerId: 's3', sellerName: 'تسلا سوريا', sellerVerified: true, isFeatured: true),
      ];
}
