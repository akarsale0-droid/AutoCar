import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_init.dart';

const adminUserPageSize = 25;

enum ManagedUserRole {
  user('user', 'مستخدم'),
  dealer('dealer', 'معرض'),
  admin('admin', 'مدير');

  const ManagedUserRole(this.value, this.labelAr);
  final String value;
  final String labelAr;

  static ManagedUserRole fromValue(Object? value) =>
      ManagedUserRole.values.firstWhere(
        (role) => role.value == value,
        orElse: () => ManagedUserRole.user,
      );
}

class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.displayName,
    required this.role,
    required this.isVerified,
    required this.isBlocked,
    this.phone,
    this.city,
    this.rating = 5,
    this.createdAt,
  });

  final String id;
  final String displayName;
  final ManagedUserRole role;
  final bool isVerified;
  final bool isBlocked;
  final String? phone;
  final String? city;
  final double rating;
  final DateTime? createdAt;

  factory ManagedUser.fromJson(Map<String, dynamic> row) => ManagedUser(
        id: row['id']?.toString() ?? '',
        displayName: row['display_name']?.toString().trim().isNotEmpty == true
            ? row['display_name'].toString()
            : 'مستخدم بدون اسم',
        role: ManagedUserRole.fromValue(row['role']),
        isVerified: row['is_verified'] == true,
        isBlocked: row['is_blocked'] == true,
        phone: row['phone']?.toString(),
        city: row['city']?.toString(),
        rating: (row['rating'] as num?)?.toDouble() ?? 5,
        createdAt: row['created_at'] == null
            ? null
            : DateTime.tryParse(row['created_at'].toString()),
      );
}

class AdminUserPage {
  const AdminUserPage({required this.search, required this.page});
  final String search;
  final int page;

  @override
  bool operator ==(Object other) =>
      other is AdminUserPage && other.search == search && other.page == page;

  @override
  int get hashCode => Object.hash(search, page);
}

class AdminManagementRepository {
  const AdminManagementRepository();

  SupabaseClient get _client {
    final client = supabaseClient;
    if (client == null) throw StateError('اتصال Supabase غير مهيّأ.');
    return client;
  }

  Future<ManagedUser?> currentProfile(String userId) async {
    final client = supabaseClient;
    if (client == null) return null;
    final row = await client
        .from('profiles')
        .select(
            'id,display_name,phone,role,is_verified,is_blocked,city,rating,created_at')
        .eq('id', userId)
        .maybeSingle();
    if (row == null) return null;
    return ManagedUser.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<ManagedUser>> listUsers(AdminUserPage page) async {
    final client = _client;
    final user = client.auth.currentUser;
    if (user == null) throw StateError('سجّل الدخول بحساب مدير أولًا.');
    final query = page.search.trim();
    var request = client.from('profiles').select(
        'id,display_name,phone,role,is_verified,is_blocked,city,rating,created_at');
    if (query.isNotEmpty) {
      request = request.ilike('display_name', '%$query%');
    }
    final start = page.page * adminUserPageSize;
    final rows = await request
        .order('created_at', ascending: false)
        .range(start, start + adminUserPageSize - 1);
    return rows
        .map((row) => ManagedUser.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<void> updateUser({
    required String userId,
    required ManagedUserRole role,
    required bool isBlocked,
    required bool isVerified,
  }) async {
    final client = _client;
    if (client.auth.currentUser == null) {
      throw StateError('انتهت الجلسة؛ سجّل الدخول مجددًا.');
    }
    await client.rpc('admin_manage_profile', params: {
      'p_user_id': userId,
      'p_role': role.value,
      'p_is_blocked': isBlocked,
      'p_is_verified': role == ManagedUserRole.dealer && isVerified,
    });
  }
}

final authUserProvider = StreamProvider<User?>((ref) {
  final client = supabaseClient;
  if (client == null) return Stream<User?>.value(null);
  return Stream<User?>.multi((controller) {
    controller.add(client.auth.currentUser);
    final subscription = client.auth.onAuthStateChange.listen(
      (state) => controller.add(state.session?.user),
      onError: controller.addError,
    );
    ref.onDispose(subscription.cancel);
  });
});

final currentProfileProvider = FutureProvider<ManagedUser?>((ref) async {
  final user = ref.watch(authUserProvider).valueOrNull;
  if (user == null) return null;
  return const AdminManagementRepository().currentProfile(user.id);
});

final adminUsersProvider =
    FutureProvider.family<List<ManagedUser>, AdminUserPage>((ref, page) async {
  return const AdminManagementRepository().listUsers(page);
});
