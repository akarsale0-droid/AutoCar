import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carsAsync = ref.watch(carsProvider(const CarFilters()));
    final brandsAsync = ref.watch(brandsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('متجر السيارات'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () => context.push('/chat/alerts')),
          IconButton(icon: const Icon(Icons.chat_bubble_outline), onPressed: () => context.push('/chat/new')),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(carsProvider(const CarFilters())),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            // Search entry
            TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'ابحث عن ماركة، موديل، مدينة...'),
              onSubmitted: (q) {
                ref.read(filtersProvider.notifier).state = CarFilters(query: q);
                context.go('/browse');
              },
            ),
            const SizedBox(height: 16),
            // Hero featured car
            carsAsync.when(
              loading: () => const SizedBox(height: 190, child: CarCardSkeleton()),
              error: (e, _) => const AppEmptyState(icon: Icons.wifi_off, title: 'لا يوجد اتصال بالإنترنت', message: 'تحقق من الشبكة ثم حاول مجدداً', actionLabel: 'إعادة المحاولة'),
              data: (cars) {
                final hero = cars.where((c) => c.isFeatured).firstOrNull ?? cars.firstOrNull;
                if (hero == null) return const SizedBox.shrink();
                return ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: () => context.push('/car/${hero.id}'),
                    child: Stack(children: [
                      SizedBox(height: 190, width: double.infinity, child: Image.network(hero.images.firstOrNull ?? '', fit: BoxFit.cover, errorBuilder: (ctx, err, st) => const ColoredBox(color: Color(0xFFDCE7F5)))),
                      Container(height: 190, decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xD90B1D3A)]))),
                      PositionedDirectional(bottom: 14, start: 16, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Chip(label: Text('🔥 عرض اليوم'), backgroundColor: AppColors.orange, labelStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w800), visualDensity: VisualDensity.compact),
                        Text('${hero.brandName} ${hero.modelName}', style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                        Text('${Formatters.price(hero.price)} · ${hero.city}', style: const TextStyle(color: Color(0xFFFFD9C2), fontSize: 12)),
                      ])),
                    ]),
                  ),
                );
              },
            ),
            _section('تصفح حسب الماركة', () => context.go('/browse')),
            brandsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => const Text('تعذّر تحميل الماركات'),
              data: (brands) => GridView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: .95, crossAxisSpacing: 10, mainAxisSpacing: 10),
                itemCount: brands.length,
                itemBuilder: (_, i) => InkWell(
                  onTap: () { ref.read(filtersProvider.notifier).state = CarFilters(brandId: brands[i].id); context.go('/browse'); },
                  child: Card(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    CircleAvatar(backgroundColor: const Color(0xFFEEF2F8), child: Text(brands[i].nameAr.characters.first, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.navy))),
                    const SizedBox(height: 6),
                    Text(brands[i].nameAr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ])),
                ),
              ),
            ),
            _section('نوع الهيكل', null),
            SizedBox(
              height: 86,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final t in const [('🚗', 'سيدان'), ('🚙', 'SUV'), ('🚘', 'هاتشباك'), ('🏎️', 'كوبيه'), ('🛻', 'بيك أب'), ('🚐', 'فان'), ('🚚', 'شاحنات'), ('⚡', 'كهربائية'), ('🔋', 'هجينة')])
                  Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: InkWell(
                    onTap: () { ref.read(filtersProvider.notifier).state = CarFilters(query: t.$2); context.go('/browse'); },
                    child: Card(child: SizedBox(width: 78, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(t.$1, style: const TextStyle(fontSize: 22)),
                      Text(t.$2, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ]))),
                  )),
              ]),
            ),
            _section('⭐ إعلانات مميزة', () => context.go('/browse')),
            carsAsync.when(
              loading: () => const Column(children: [CarCardSkeleton(), SizedBox(height: 12), CarCardSkeleton()]),
              error: (ctx, err) => const SizedBox.shrink(),
              data: (cars) => Column(children: [
                for (final c in cars.where((c) => c.isFeatured).take(4)) ...[
                  CarCard(car: c, onTap: () => context.push('/car/${c.id}')),
                  const SizedBox(height: 12),
                ],
              ]),
            ),
            _section('أحدث الإعلانات', () => context.go('/browse')),
            carsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (ctx, err) => const SizedBox.shrink(),
              data: (cars) => GridView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .62, crossAxisSpacing: 12, mainAxisSpacing: 12),
                itemCount: cars.length > 6 ? 6 : cars.length,
                itemBuilder: (_, i) => CarCard(car: cars[i], onTap: () => context.push('/car/${cars[i].id}')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, VoidCallback? onMore) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 12),
        child: Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
          if (onMore != null) TextButton(onPressed: onMore, child: const Text('عرض الكل ←')),
        ]),
      );
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
