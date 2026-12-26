import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/formatters.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

/// Admin dashboard. Server-side guard: RLS only allows role='admin'
/// (profiles.role) to update status / manage brands — never trust client.
class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});
  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final cars = ref.watch(carsProvider(const CarFilters())).valueOrNull ?? MockData.cars;
    final brands = ref.watch(brandsProvider).valueOrNull ?? MockData.brands;
    return Scaffold(
      appBar: AppBar(title: const Text('🛡️ لوحة المدير'), actions: const [
        Padding(padding: EdgeInsetsDirectional.only(end: 12), child: Center(child: Chip(label: Text('صلاحية من السيرفر'), visualDensity: VisualDensity.compact))),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
        GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.7, crossAxisSpacing: 10, mainAxisSpacing: 10, children: const [
          _Stat('12,480', 'إعلان نشط', '▲ 12% هذا الشهر'),
          _Stat('48,210', 'مستخدم', '▲ 8%'),
          _Stat('37', 'بانتظار المراجعة', ''),
          _Stat('9', 'بلاغات مفتوحة', ''),
        ]),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('📈 الإعلانات المنشورة — آخر 7 أيام', style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          SizedBox(height: 110, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final v in <double>[45, 62, 88, 70, 55, 95, 78])
              Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Container(height: v, decoration: BoxDecoration(color: v > 85 ? AppColors.orange : AppColors.navy, borderRadius: BorderRadius.circular(8))))),
          ])),
        ]))),
        const SizedBox(height: 14),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('الإعلانات')),
            ButtonSegment(value: 1, label: Text('المستخدمون')),
            ButtonSegment(value: 2, label: Text('البلاغات')),
            ButtonSegment(value: 3, label: Text('الماركات')),
          ],
          selected: {_tab},
          onSelectionChanged: (s) => setState(() => _tab = s.first),
        ),
        const SizedBox(height: 12),
        if (_tab == 0)
          if (cars.isEmpty) const AppEmptyState(icon: Icons.check_circle, title: 'لا إعلانات بانتظار المراجعة')
          else for (final c in cars.take(8))
            Card(child: ListTile(
              leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 52, height: 40, child: Image.network(c.images.firstOrNull ?? '', fit: BoxFit.cover, errorBuilder: (ctx, err, st) => const ColoredBox(color: Color(0xFFDCE7F5))))),
              title: Text('${c.brandName} ${c.modelName} · ${c.year}'),
              subtitle: Text('${c.sellerName} · ${Formatters.price(c.price)}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: () => _act('تمت الموافقة على الإعلان ✓')),
                IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () => _act('تم رفض الإعلان')),
              ]),
            )),
        if (_tab == 1)
          for (final u in const [('عبدالله محمد', 'معرض موثّق ✓ · 6 إعلانات'), ('محمد الشمري', 'فردي · إعلانان'), ('سارة العتيبي', 'فردية · إعلان واحد'), ('الخليج للسيارات', 'معرض موثّق ✓ · 24 إعلاناً')])
            Card(child: ListTile(
              leading: CircleAvatar(child: Text(u.$1.characters.first)),
              title: Text(u.$1), subtitle: Text(u.$2),
              trailing: OutlinedButton(onPressed: () => _act('فتح ملف المستخدم ${u.$1}'), child: const Text('إدارة')),
            )),
        if (_tab == 2)
          for (final r in const [('بلاغ: صور مسروقة', 'على إعلان هيونداي النترا — بانتظار التحقق'), ('بلاغ: سعر مضلل', 'على إعلان BMW X5 — تم التواصل مع البائع'), ('بلاغ محلول', 'إعلان مكرر — تم حذفه')])
            Card(child: ListTile(
              leading: const Icon(Icons.report_problem, color: Colors.orange),
              title: Text(r.$1), subtitle: Text(r.$2),
              trailing: FilledButton(onPressed: () => _act('فتح البلاغ في صفحة المراجعة'), child: const Text('فتح')),
            )),
        if (_tab == 3) ...[
          for (final b in brands.take(6))
            Card(child: ListTile(
              leading: CircleAvatar(child: Text(b.nameAr.characters.first)),
              title: Text('${b.nameAr} (${b.nameEn})'),
              subtitle: Text('${b.models.length} موديلات'),
              trailing: OutlinedButton(onPressed: () => _act('تعديل ماركة ${b.nameAr} من قاعدة البيانات'), child: const Text('تعديل')),
            )),
          FilledButton.icon(onPressed: () => _act('أضف ماركة جديدة — تُدار من جدول brands'), icon: const Icon(Icons.add), label: const Text('إضافة ماركة')),
        ],
      ]),
    );
  }

  void _act(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label, this.delta);
  final String value, label, delta;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w700, fontSize: 12)),
        if (delta.isNotEmpty) Text(delta, style: const TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w800)),
      ])));
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
