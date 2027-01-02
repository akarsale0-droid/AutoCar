import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import 'admin_repository.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});
  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  final _search = TextEditingController();
  int _page = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentProfileProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة المستخدمين'),
        actions: [
          IconButton(
            tooltip: 'تحديث القائمة',
            onPressed: () => _refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _message('تعذّر التحقق من صلاحية الحساب.'),
        data: (user) {
          if (user == null) return _denied('سجّل الدخول بحساب مدير للوصول.');
          if (user.isBlocked) return _denied('هذا الحساب موقوف.');
          if (user.role != ManagedUserRole.admin) {
            return _denied('هذه الصفحة متاحة لمديري النظام فقط.');
          }
          return _usersBody();
        },
      ),
    );
  }

  Widget _usersBody() {
    final page = AdminUserPage(search: _search.text.trim(), page: _page);
    final users = ref.watch(adminUsersProvider(page));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() => _page = 0),
            decoration: InputDecoration(
              hintText: 'ابحث بالاسم الظاهر',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _search.clear();
                        setState(() => _page = 0);
                      },
                      icon: const Icon(Icons.close),
                    ),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Row(children: [
            Icon(Icons.security, size: 17, color: Color(0xFFFF6B1A)),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                'الصلاحيات تُتحقق على الخادم. الحسابات تُوقَف بدل حذفها لحفظ السجل.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ]),
        ),
        Expanded(
          child: users.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _message('تعذّر جلب المستخدمين: $error'),
            data: (items) {
              if (items.isEmpty) {
                return const Center(child: Text('لا توجد حسابات مطابقة.'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 7),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final initial = item.displayName.isEmpty
                      ? '؟'
                      : item.displayName.characters.first;
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: item.isBlocked
                            ? Colors.red.shade50
                            : const Color(0xFFFFF0E7),
                        child: Text(initial,
                            style: const TextStyle(
                                color: Color(0xFF0B1D3A),
                                fontWeight: FontWeight.w800)),
                      ),
                      title: Text(item.displayName,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Wrap(spacing: 6, runSpacing: 4, children: [
                          _tag(item.role.labelAr, _roleColor(item.role)),
                          if (item.role == ManagedUserRole.dealer &&
                              item.isVerified)
                            _tag('معرض موثّق', Colors.teal),
                          if (item.isBlocked) _tag('موقوف', Colors.red),
                          if (item.phone != null && item.phone!.isNotEmpty)
                            Text(item.phone!,
                                style: const TextStyle(fontSize: 12)),
                        ]),
                      ),
                      trailing: IconButton(
                        tooltip: 'إدارة الحساب',
                        icon: const Icon(Icons.manage_accounts_outlined),
                        onPressed: () => _editUser(item),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        _pagination(users.valueOrNull?.length ?? 0),
      ],
    );
  }

  Widget _pagination(int count) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(
              onPressed: _page == 0 ? null : () => setState(() => _page--),
              icon: const Icon(Icons.chevron_left),
              tooltip: 'الصفحة السابقة',
            ),
            Text('صفحة ${_page + 1}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            IconButton(
              onPressed: count < adminUserPageSize
                  ? null
                  : () => setState(() => _page++),
              icon: const Icon(Icons.chevron_right),
              tooltip: 'الصفحة التالية',
            ),
          ]),
        ),
      );

  Future<void> _editUser(ManagedUser user) async {
    var role = user.role;
    var blocked = user.isBlocked;
    var verified = user.isVerified;
    final currentId = ref.read(authUserProvider).valueOrNull?.id;
    final isSelf = currentId == user.id;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('إدارة الحساب'),
          content: SizedBox(
            width: 420,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(user.displayName,
                    style: const TextStyle(fontWeight: FontWeight.w900)),
              ),
              if (isSelf)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'لا يمكن تعديل صلاحية حسابك الحالي أو إيقافه.',
                    style: TextStyle(color: Colors.deepOrange),
                  ),
                ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ManagedUserRole>(
                value: role,
                decoration: const InputDecoration(labelText: 'نوع الحساب'),
                items: ManagedUserRole.values
                    .map((r) => DropdownMenuItem(value: r, child: Text(r.labelAr)))
                    .toList(),
                onChanged: isSelf
                    ? null
                    : (value) {
                        if (value != null) setDialogState(() => role = value);
                      },
              ),
              if (role == ManagedUserRole.dealer)
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('معرض موثّق'),
                  value: verified,
                  onChanged: (value) =>
                      setDialogState(() => verified = value),
                ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('إيقاف الحساب'),
                subtitle: const Text('يمنع الحساب من استخدام الخدمات المحمية.'),
                value: blocked,
                onChanged: isSelf
                    ? null
                    : (value) => setDialogState(() => blocked = value),
              ),
              const Text(
                'الخادم يمنع إيقاف آخر مدير نشط، حتى عند تجاوز واجهة التطبيق.',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('إلغاء')),
            FilledButton(
              onPressed: isSelf
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: const Text('حفظ التغييرات'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    try {
      await const AdminManagementRepository().updateUser(
        userId: user.id,
        role: role,
        isBlocked: blocked,
        isVerified: verified,
      );
      _refresh();
      ref.invalidate(currentProfileProvider);
      if (mounted) _notice('تم تحديث صلاحيات الحساب.');
    } catch (error) {
      if (mounted) _notice('لم تُحفظ التغييرات: $error');
    }
  }

  void _refresh() {
    ref.invalidate(adminUsersProvider);
    ref.invalidate(currentProfileProvider);
  }

  Widget _denied(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.go('/profile'),
              child: const Text('العودة إلى الحساب'),
            ),
          ]),
        ),
      );

  Widget _message(String message) => Center(
        child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(message, textAlign: TextAlign.center)),
      );

  Widget _tag(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.w700)),
      );

  Color _roleColor(ManagedUserRole role) => switch (role) {
        ManagedUserRole.user => Colors.blueGrey,
        ManagedUserRole.dealer => Colors.teal,
        ManagedUserRole.admin => const Color(0xFF0B1D3A),
      };

  void _notice(String value) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
}
