import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../cars/car_model.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(userNameProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final cars = ref.watch(carsProvider(const CarFilters())).valueOrNull ?? MockData.cars;
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 100), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF0B1D3A), Color(0xFF14305C)])),
          child: Row(children: [
            const CircleAvatar(radius: 26, backgroundColor: Color(0xFFFF6B1A), child: Text('ع', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(name, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                const Icon(Icons.verified, color: Color(0xFF1D9BF0), size: 18),
              ]),
              const Text('معرض النخبة للسيارات · دمشق', style: TextStyle(color: Color(0xFF9FB2D0), fontSize: 12)),
              const Text('عضو منذ 2021 · ⭐ 4.9 (132 تقييم)', style: TextStyle(color: Color(0xFFFFD9C2), fontSize: 12, fontWeight: FontWeight.w700)),
            ])),
          ]),
        ),
        const SizedBox(height: 14),
        const Text('إعلاناتي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        DefaultTabController(
          length: 4,
          child: Column(children: [
            const TabBar(isScrollable: true, tabs: [
              Tab(text: 'منشور'), Tab(text: 'قيد المراجعة'), Tab(text: 'مرفوض'), Tab(text: 'مباع'),
            ]),
            SizedBox(height: 320, child: TabBarView(children: [
              _adsTab(cars, AdStatus.published, context),
              _adsTab(cars, AdStatus.pending, context),
              _adsTab(cars, AdStatus.rejected, context),
              _adsTab(cars, AdStatus.sold, context),
            ])),
          ]),
        ),
        const SizedBox(height: 14),
        _row(Icons.chat_bubble_outline, 'محادثاتي', 'رسائل المشترين والبائعين', () => context.push('/chat/list')),
        _row(Icons.notifications_outlined, 'الإشعارات', 'تنبيهات البحث والعروض', () => context.push('/chat/alerts')),
        if (isAdmin) _row(Icons.admin_panel_settings_outlined, 'لوحة المدير', 'إعلانات، مستخدمون، بلاغات، إحصائيات', () => context.push('/admin')),
        _row(Icons.language, 'اللغة', 'العربية (RTL) / English', () {}),
        _row(Icons.dark_mode_outlined, 'المظهر', 'فاتح / داكن / حسب النظام', () {}),
        _row(Icons.currency_exchange, 'عملة العرض', 'ليرة سورية جديدة + الدولار الأمريكي', () {}),
        _row(Icons.account_balance_outlined, 'سعر الصرف الرسمي', AppConfig.exchangeRateSourceAr, () {}),
        const SizedBox(height: 8),
        const Text('الدعم والتواصل', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        _row(Icons.chat, 'واتساب الدعم', AppConfig.supportWhatsAppDisplay, () => launchUrl(Uri.parse(AppConfig.supportWhatsAppUrl), mode: LaunchMode.externalApplication)),
        _row(Icons.email_outlined, 'البريد الإلكتروني للدعم', AppConfig.supportEmail, () => launchUrl(Uri.parse(AppConfig.supportEmailUrl))),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => ref.read(authStateProvider.notifier).state = false, child: const Text('تسجيل الخروج', style: TextStyle(color: Colors.red))),
      ]),
    );
  }

  Widget _adsTab(List<Car> cars, AdStatus status, BuildContext context) {
    final list = cars.where((c) => c.status == status).toList();
    if (list.isEmpty) return const AppEmptyState(icon: Icons.directions_car_outlined, title: 'لا إعلانات هنا', message: 'إعلاناتك بهذه الحالة ستظهر هنا');
    return ListView.builder(itemCount: list.length, itemBuilder: (_, i) {
      final c = list[i];
      return ListTile(
        leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 56, height: 42, child: Image.network(c.images.firstOrNull ?? '', fit: BoxFit.cover, errorBuilder: (ctx, err, st) => const ColoredBox(color: Color(0xFFDCE7F5))))),
        title: Text('${c.brandName} ${c.modelName} · ${c.year}'),
        subtitle: Text('${Formatters.price(c.price)} · 👁 ${c.views}'),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => context.push('/car/${c.id}'),
      );
    });
  }

  Widget _row(IconData icon, String title, String sub, VoidCallback onTap) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(leading: Icon(icon), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Text(sub), trailing: const Icon(Icons.chevron_left), onTap: onTap),
      );
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
