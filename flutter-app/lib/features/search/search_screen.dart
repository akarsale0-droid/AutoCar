import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/formatters.dart';
import '../../core/providers.dart';
import '../../core/widgets/common_widgets.dart';
import '../cars/car_model.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  CarCondition? _cond;

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(filtersProvider);
    final async = ref.watch(carsProvider(filters));
    return Scaffold(
      appBar: AppBar(
        title: const Text('تصفح السيارات'),
        actions: [
          IconButton(icon: const Icon(Icons.tune), tooltip: 'الفلاتر', onPressed: _openFilters),
          IconButton(icon: const Icon(Icons.bookmark_add_outlined), tooltip: 'حفظ البحث مع تنبيه', onPressed: () =>
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🔖 تم حفظ البحث — سننبّهك عند نشر سيارة مطابقة')))),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SegmentedButton<CarCondition?>(
            segments: const [
              ButtonSegment(value: null, label: Text('الكل')),
              ButtonSegment(value: CarCondition.newCar, label: Text('جديدة')),
              ButtonSegment(value: CarCondition.used, label: Text('مستعملة')),
            ],
            selected: {_cond},
            onSelectionChanged: (s) {
              setState(() => _cond = s.first);
              ref.read(filtersProvider.notifier).state = filters.copyWith(condition: _cond);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(children: [
            Expanded(child: DropdownButtonFormField<String>(
              value: filters.sort,
              decoration: const InputDecoration(labelText: 'الترتيب', isDense: true),
              items: const [
                DropdownMenuItem(value: 'newest', child: Text('الأحدث أولاً')),
                DropdownMenuItem(value: 'priceAsc', child: Text('السعر: من الأقل')),
                DropdownMenuItem(value: 'priceDesc', child: Text('السعر: من الأعلى')),
                DropdownMenuItem(value: 'kmAsc', child: Text('الأقل كيلومترات')),
                DropdownMenuItem(value: 'yearDesc', child: Text('الأحدث سنة')),
              ],
              onChanged: (v) => ref.read(filtersProvider.notifier).state = filters.copyWith(sort: v),
            )),
            const SizedBox(width: 10),
            TextButton.icon(
              onPressed: () => ref.read(filtersProvider.notifier).state = const CarFilters(),
              icon: const Icon(Icons.filter_alt_off), label: const Text('إعادة تعيين'),
            ),
          ]),
        ),
        Expanded(
          child: async.when(
            loading: () => GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .62, crossAxisSpacing: 12, mainAxisSpacing: 12),
              itemCount: 6, itemBuilder: (ctx, err) => const CarCardSkeleton(),
            ),
            error: (e, _) => AppEmptyState(
              icon: Icons.wifi_off, title: 'انقطع الاتصال',
              message: 'لا يمكن تحميل السيارات الآن. تحقق من الإنترنت وحاول مجدداً.',
              actionLabel: 'إعادة المحاولة',
              onAction: () => ref.invalidate(carsProvider(filters)),
            ),
            data: (cars) => cars.isEmpty
                ? const AppEmptyState(icon: Icons.search_off, title: 'لا توجد نتائج مطابقة', message: 'جرّب توسيع نطاق السعر أو إزالة بعض الفلاتر')
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .62, crossAxisSpacing: 12, mainAxisSpacing: 12),
                    itemCount: cars.length,
                    itemBuilder: (_, i) => CarCard(car: cars[i], onTap: () => context.push('/car/${cars[i].id}')),
                  ),
          ),
        ),
      ]),
    );
  }

  void _openFilters() {
    var f = ref.read(filtersProvider);
    showModalBottomSheet<void>(
      context: context, isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) {
        Widget dropdown(String label, String? value, List<String> options, void Function(String?) onPick) =>
            DropdownButtonFormField<String>(
              value: value, decoration: InputDecoration(labelText: label),
              items: [const DropdownMenuItem(value: null, child: Text('الكل')), for (final o in options) DropdownMenuItem(value: o, child: Text(o))],
              onChanged: (v) { setSheet(() {}); onPick(v); },
            );
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('⛃ فلترة متقدمة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            dropdown('الوقود', f.fuel, const ['بنزين', 'ديزل', 'كهرباء', 'هجين'], (v) => f = f.copyWith(fuel: v)),
            const SizedBox(height: 12),
            dropdown('ناقل الحركة', f.transmission, const ['أوتوماتيك', 'عادي'], (v) => f = f.copyWith(transmission: v)),
            const SizedBox(height: 12),
            dropdown('المدينة', f.city, const ['دمشق', 'حلب', 'حمص', 'اللاذقية', 'طرطوس', 'حماة', 'إدلب', 'درعا', 'السويداء', 'دير الزور', 'الحسكة', 'القامشلي', 'ريف دمشق'], (v) => f = f.copyWith(city: v)),
            const SizedBox(height: 12),
            dropdown('اللون', f.color, const ['أبيض', 'أسود', 'فضي', 'أحمر', 'أزرق', 'رمادي'], (v) => f = f.copyWith(color: v)),
            const SizedBox(height: 12),
            Text('السعر الأقصى: ${f.priceMax == null ? 'أي سعر' : '${Formatters.price(f.priceMax!)}'}'),
            Slider(value: f.priceMax ?? 10000000, min: 100000, max: 10000000, divisions: 99,
                label: '${(f.priceMax ?? 10000000).toInt()} ل.س',
                onChanged: (v) => setSheet(() => f = f.copyWith(priceMax: v >= 10000000 ? null : v))),
            Text('الكيلومترات القصوى: ${f.kmMax == null ? 'أي عدد' : '${f.kmMax} كم'}'),
            Slider(value: (f.kmMax ?? 300000).toDouble(), min: 0, max: 300000, divisions: 60,
                onChanged: (v) => setSheet(() => f = f.copyWith(kmMax: v >= 300000 ? null : v.toInt()))),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () { f = const CarFilters(); setSheet(() {}); }, child: const Text('إعادة تعيين'))),
              const SizedBox(width: 10),
              Expanded(child: FilledButton(onPressed: () {
                ref.read(filtersProvider.notifier).state = f;
                Navigator.pop(ctx);
              }, child: const Text('عرض النتائج'))),
            ]),
          ])),
        );
      }),
    );
  }
}
