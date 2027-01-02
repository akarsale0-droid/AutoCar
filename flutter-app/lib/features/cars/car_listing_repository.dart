import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_init.dart';
import '../../core/providers.dart' show demoSellerId, loadDemoOwnedCars;
import 'car_model.dart';

const _carImagesBucket = 'car-images';

class CarListingRepository {
  const CarListingRepository();

  Future<void> update(Car original, Car updated,
      {List<String> newPhotoPaths = const []}) async {
    if (original.id != updated.id) {
      throw ArgumentError('لا يمكن تغيير معرّف الإعلان أثناء التعديل.');
    }

    final client = supabaseClient;
    if (client == null) {
      if (newPhotoPaths.isNotEmpty) {
        throw StateError('رفع صور جديدة يتطلب اتصالًا بحساب التطبيق.');
      }
      if (original.sellerId != demoSellerId) {
        throw StateError('لا يمكنك تعديل إعلان لا تملكه.');
      }
      final prefs = await SharedPreferences.getInstance();
      final owned = await loadDemoOwnedCars();
      final index = owned.indexWhere((car) => car.id == original.id);
      if (index < 0) throw StateError('الإعلان غير موجود ضمن إعلاناتك.');
      owned[index] = updated;
      await prefs.setString(
        'store_car_demo_my_cars_v1',
        jsonEncode(owned.map((car) => car.toJson()).toList()),
      );
      return;
    }

    final user = client.auth.currentUser;
    if (user == null || user.id != original.sellerId) {
      throw StateError('سجّل الدخول بحساب مالك الإعلان لإجراء التعديل.');
    }

    final uploadedUrls = <String>[];
    for (var i = 0; i < newPhotoPaths.length; i++) {
      final path =
          '${user.id}/${original.id}/${DateTime.now().microsecondsSinceEpoch}_$i.jpg';
      await client.storage.from(_carImagesBucket).upload(
            path,
            File(newPhotoPaths[i]),
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
      uploadedUrls
          .add(client.storage.from(_carImagesBucket).getPublicUrl(path));
    }

    final payload = <String, dynamic>{
      'trim': updated.trim,
      'year': updated.year,
      'price': updated.price,
      'km': updated.km,
      'condition': updated.condition == CarCondition.newCar ? 'new' : 'used',
      'fuel': updated.fuel,
      'transmission': updated.transmission,
      'body_type': updated.bodyType,
      'city': updated.city,
      'color': updated.color,
      'engine': updated.engine,
      'images': [...updated.images, ...uploadedUrls],
      'video_url': updated.videoUrl,
      'body_parts': {
        for (final entry in updated.bodyParts.entries)
          entry.key: entry.value.name,
      },
      'description': updated.description,
    };

    if (updated.brandName != original.brandName ||
        updated.modelName != original.modelName) {
      final brand = await client
          .from('brands')
          .select('id')
          .eq('name_ar', updated.brandName)
          .maybeSingle();
      if (brand == null)
        throw StateError('الماركة غير موجودة في قائمة الماركات.');
      final model = await client
          .from('models')
          .select('id')
          .eq('brand_id', brand['id'])
          .eq('name_ar', updated.modelName)
          .maybeSingle();
      if (model == null)
        throw StateError('الموديل غير موجود ضمن الماركة المختارة.');
      payload['brand_id'] = brand['id'];
      payload['model_id'] = model['id'];
    }

    final row = await client
        .from('cars')
        .update(payload)
        .eq('id', original.id)
        .eq('seller_id', user.id)
        .select('id')
        .maybeSingle();
    if (row == null)
      throw StateError('تعذّر حفظ التغييرات؛ تحقّق من ملكية الإعلان.');
  }

  Future<void> delete(Car car) async {
    final client = supabaseClient;
    if (client == null) {
      if (car.sellerId != demoSellerId) {
        throw StateError('لا يمكنك حذف إعلان لا تملكه.');
      }
      final prefs = await SharedPreferences.getInstance();
      final owned = await loadDemoOwnedCars();
      final remaining = owned.where((item) => item.id != car.id).toList();
      if (remaining.length == owned.length) {
        throw StateError('الإعلان غير موجود ضمن إعلاناتك.');
      }
      await prefs.setString(
        'store_car_demo_my_cars_v1',
        jsonEncode(remaining.map((item) => item.toJson()).toList()),
      );
      return;
    }

    final user = client.auth.currentUser;
    if (user == null || user.id != car.sellerId) {
      throw StateError('سجّل الدخول بحساب مالك الإعلان لإجراء الحذف.');
    }
    final row = await client
        .from('cars')
        .delete()
        .eq('id', car.id)
        .eq('seller_id', user.id)
        .select('id')
        .maybeSingle();
    if (row == null) throw StateError('تعذّر حذف الإعلان؛ تحقّق من ملكيته.');
    await _removeOwnedImages(client, user.id, car.images);
  }

  Future<void> _removeOwnedImages(
    SupabaseClient client,
    String userId,
    List<String> urls,
  ) async {
    final paths = <String>[];
    for (final url in urls) {
      final segments = Uri.tryParse(url)?.pathSegments;
      if (segments == null) continue;
      final bucketIndex = segments.indexOf(_carImagesBucket);
      if (bucketIndex < 0 || bucketIndex + 1 >= segments.length) continue;
      final path = segments.skip(bucketIndex + 1).join('/');
      if (path.startsWith('$userId/')) paths.add(path);
    }
    if (paths.isEmpty) return;
    try {
      await client.storage.from(_carImagesBucket).remove(paths);
    } catch (_) {
      // The listing is already deleted; an orphaned image must not undo that.
    }
  }
}
