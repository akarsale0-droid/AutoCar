import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/formatters.dart';
import '../../core/providers.dart';
import '../../core/widgets/common_widgets.dart';
import '../cars/car_model.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favoritesProvider);
    final compare = ref.watch(compareProvider);
    final cars = ref.watch(carsProvider(const CarFilters())).valueOrNull ?? MockData.cars;
    final favCars = cars.where((c) => favs.contains(c.id)).toList();
    final cmpCars = cars.where((c) => compare.contains(c.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: favCars.isEmpty
          ? const AppEmptyState(icon: Icons.favorite_border, title: 'لا توجد سيارات مفضلة بعد', message: 'اضغط القلب على أي سيارة لحفظها هنا ومقارنتها')
          : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 120), children: [
              const Text('حدد حتى 3 سيارات للمقارنة المباشرة', style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 10),
              for (final c in favCars) ...[
                CarCard(car: c, onTap: () => context.push('/car/${c.id}')),
                const SizedBox(height: 12),
              ],
            ]),
      bottomNavigationBar: cmpCars.isEmpty
          ? null
          : SafeArea(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton.icon(
                icon: const Icon(Icons.balance),
                label: Text('قارن ${cmpCars.length} سيارة'),
                onPressed: () => _compare(context, cmpCars),
              ),
            )),
    );
  }

  void _compare(BuildContext context, List<Car> cars) {
    int score(Car c) => BodyParts.scorePercent(c.bodyParts);
    Widget row(String label, String Function(Car) f, num? Function(Car)? best) {
      num? bestV;
      if (best != null) {
        final vals = cars.map(best).whereType<num>().toList();
        final lowerWins = label == 'السعر' || label == 'الكيلومترات';
        if (vals.isNotEmpty) bestV = vals.reduce((a, b) => (lowerWins ? a < b : a > b) ? a : b);
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(children: [
          Expanded(flex: 3, child: Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w700))),
          for (final c in cars)
            Expanded(flex: 3, child: Text(best != null && best(c) == bestV ? '${f(c)} ✓' : f(c),
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: best != null && best(c) == bestV ? FontWeight.w900 : FontWeight.w600,
                    color: best != null && best(c) == bestV ? Colors.green : null))),
        ]),
      );
    }

    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('⚖️ مقارنة السيارات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Row(children: [
              const Expanded(flex: 3, child: Text('')),
              for (final c in cars) Expanded(flex: 3, child: Text('${c.brandName} ${c.modelName}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900))),
            ]),
            const Divider(),
            row('السعر', (c) => Formatters.price(c.price), (c) => c.price),
            row('السنة', (c) => '${c.year}', (c) => c.year),
            row('الكيلومترات', (c) => '${c.km}', (c) => c.km),
            row('الوقود', (c) => c.fuel, null),
            row('ناقل الحركة', (c) => c.transmission, null),
            row('المحرك', (c) => c.engine ?? '-', null),
            row('المدينة', (c) => c.city, null),
            row('نظافة الهيكل', (c) => '${score(c)}%', (c) => score(c)),
            const SizedBox(height: 8),
            const Text('✓ تعني الأفضل في هذا البند بين السيارات المقارنة', style: TextStyle(color: Colors.grey, fontSize: 11)),
          ]),
        ));
  }
}
