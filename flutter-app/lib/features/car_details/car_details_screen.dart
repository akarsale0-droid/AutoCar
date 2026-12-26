import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../cars/car_model.dart';

class CarDetailsScreen extends ConsumerWidget {
  const CarDetailsScreen({super.key, required this.carId});
  final String carId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(carsProvider(const CarFilters()));
    final car = async.valueOrNull?.where((c) => c.id == carId).firstOrNull ??
        MockData.cars.where((c) => c.id == carId).firstOrNull;
    if (car == null) {
      return Scaffold(appBar: AppBar(), body: const AppEmptyState(icon: Icons.directions_car, title: 'الإعلان غير موجود', message: 'ربما تم حذفه أو بيعه'));
    }
    final score = BodyParts.scorePercent(car.bodyParts);
    return Scaffold(
      appBar: AppBar(title: Text('${car.brandName} ${car.modelName}')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 110), children: [
        // Gallery with zoom (tap) + thumbnails
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Hero(
            tag: 'car-${car.id}',
            child: GestureDetector(
              onTap: () => _zoom(context, car),
              child: AspectRatio(aspectRatio: 16 / 9, child: CachedNetworkImage(imageUrl: car.images.firstOrNull ?? '', fit: BoxFit.cover)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          for (final img in car.images.take(5))
            Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 52, height: 38, child: CachedNetworkImage(imageUrl: img, fit: BoxFit.cover)))),
          Chip(avatar: const Icon(Icons.photo_camera, size: 16), label: Text('${car.images.length} صور')),
          const Spacer(),
          Chip(avatar: const Icon(Icons.visibility, size: 16), label: Text('${car.views} مشاهدة')),
        ]),
        if (car.videoUrl != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(icon: const Icon(Icons.play_circle), label: const Text('مشاهدة فيديو السيارة'), onPressed: () => launchUrl(Uri.parse(car.videoUrl!))),
        ],
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: Text('${car.brandName} ${car.modelName} ${car.trim ?? ''}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
          Chip(label: Text(car.condition == CarCondition.newCar ? 'جديدة' : 'مستعملة'), backgroundColor: car.condition == CarCondition.newCar ? AppColors.success : Colors.amber.shade100),
        ]),
        Text('📍 ${car.city} · ${car.year}', style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(height: 6),
        Text(Formatters.price(car.price), style: const TextStyle(color: AppColors.orange, fontSize: 24, fontWeight: FontWeight.w900)),
        Text('≈ ${Formatters.price(car.price / AppConfig.usdToLocalRate, usd: true)} دولار أمريكي · بسعر المصرف المركزي السوري', style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 14),
        GridView.count(crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.05, mainAxisSpacing: 10, crossAxisSpacing: 10, children: [
          _spec('📅', '${car.year}', 'السنة'),
          _spec('🛣️', Formatters.km(car.km), 'العداد'),
          _spec('⛽', car.fuel, 'الوقود'),
          _spec('⚙️', car.transmission, 'ناقل الحركة'),
          _spec('🎨', car.color, 'اللون'),
          _spec('🔧', car.engine ?? '-', 'المحرك'),
        ]),
        _card('📋 الوصف من البائع', Text(car.description ?? 'لا يوجد وصف إضافي.', style: const TextStyle(height: 1.9, color: Color(0xFF3D4E69)))),
        _card('🔍 فحص الهيكل — حالة كل قطعة', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Text('انقر أي قطعة في الرسم لعرض حالتها كما وثّقها البائع:', style: TextStyle(color: Colors.grey, fontSize: 12))),
            Chip(label: Text('نظافة الهيكل $score%'), backgroundColor: score >= 80 ? const Color(0xFFDFF6E8) : const Color(0xFFFFF3D6)),
          ]),
          const SizedBox(height: 10),
          BodyDiagram(parts: car.bodyParts),
        ])),
        _card('👤 البائع', Row(children: [
          CircleAvatar(backgroundColor: AppColors.navy, child: Text(car.sellerName.characters.firstOrNull ?? '؟', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(car.sellerName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
              if (car.sellerVerified) const Padding(padding: EdgeInsetsDirectional.only(start: 4), child: Icon(Icons.verified, color: Color(0xFF1D9BF0), size: 18)),
            ]),
            Text(car.sellerVerified ? 'معرض موثّق ✓' : 'بائع فردي', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ])),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: AppColors.navy), onPressed: () => context.push('/chat/${car.id}'), child: const Text('محادثة')),
        ])),
        _card('مواصفات إضافية', Column(children: [
          _kv('نوع الهيكل', car.bodyType), _kv('الفئة', car.trim ?? '-'), _kv('المحرك', car.engine ?? '-'),
          _kv('الوقود', car.fuel), _kv('ناقل الحركة', car.transmission), _kv('المدينة', car.city), _kv('اللون', car.color),
        ])),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.flag_outlined), label: const Text('إبلاغ'), onPressed: () => _report(context))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.block), label: const Text('حظر البائع'), onPressed: () =>
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حظر البائع وإخفاء إعلاناته 🚫'))))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.share), label: const Text('مشاركة'), onPressed: () =>
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الإعلان ✓'))))),
        ]),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(children: [
            Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: AppColors.navy), icon: const Icon(Icons.call), label: const Text('اتصال'),
                onPressed: () { if (car.sellerPhone != null) launchUrl(Uri.parse('tel:${car.sellerPhone}')); })),
            const SizedBox(width: 10),
            Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF22C15E)), icon: const Icon(Icons.chat), label: const Text('واتساب'),
                onPressed: () { if (car.sellerPhone != null) launchUrl(Uri.parse('https://wa.me/${car.sellerPhone}')); })),
            const SizedBox(width: 10),
            Expanded(child: FilledButton.icon(icon: const Icon(Icons.forum), label: const Text('محادثة'), onPressed: () => context.push('/chat/${car.id}'))),
          ]),
        ),
      ),
    );
  }

  Widget _spec(String icon, String value, String label) => Card(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12), textAlign: TextAlign.center),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ]));

  Widget _card(String title, Widget child) => Card(
        margin: const EdgeInsets.only(top: 14),
        child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10), child,
        ])),
      );

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [Expanded(child: Text(k, style: const TextStyle(color: Colors.grey))), Text(v, style: const TextStyle(fontWeight: FontWeight.w800))]),
      );

  void _zoom(BuildContext context, Car car) => showDialog<void>(
        context: context,
        builder: (_) => Dialog(child: InteractiveViewer(child: CachedNetworkImage(imageUrl: car.images.firstOrNull ?? '', fit: BoxFit.contain))),
      );

  void _report(BuildContext context) {
    String? sel;
    showModalBottomSheet<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('⚠️ إبلاغ عن هذا الإعلان', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            for (final r in const ['صور مسروقة / غير حقيقية', 'سعر مضلل أو احتيال', 'السيارة غير متوفرة', 'بيانات تواصل وهمية', 'إعلان مكرر'])
              CheckboxListTile(title: Text(r), value: sel == r, onChanged: (_) => setS(() => sel = r)),
            FilledButton(onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('شكراً! تم إرسال البلاغ لفريق المراجعة ✓')));
            }, child: const Text('إرسال البلاغ')),
          ]),
        )));
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
