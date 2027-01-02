import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/providers.dart';
import '../cars/car_listing_repository.dart';
import '../cars/car_model.dart';

/// 4-step sell wizard: basics → specs → photos (≤15, compressed) → body diagram.
/// Draft autosaves to SharedPreferences and restores on reopen.
class SellScreen extends ConsumerStatefulWidget {
  const SellScreen({super.key, this.car});
  final Car? car;
  @override
  ConsumerState<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends ConsumerState<SellScreen> {
  int _step = 0;
  final _brand = TextEditingController(text: 'تويوتا');
  final _model = TextEditingController(text: 'كامري');
  final _price = TextEditingController();
  final _km = TextEditingController();
  final _desc = TextEditingController();
  String _year = '2022',
      _fuel = 'بنزين',
      _trans = 'أوتوماتيك',
      _color = 'أبيض',
      _engine = '2.0L',
      _city = 'دمشق',
      _cond = 'used';
  List<XFile> _photos = [];
  Map<String, PartState> _parts = BodyParts.allOriginal();
  String _draftAt = '';
  final List<String> _existingImages = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final car = widget.car;
    if (car == null) {
      _restore();
    } else {
      _brand.text = car.brandName;
      _model.text = car.modelName;
      _price.text = car.price
          .toStringAsFixed(car.price.truncateToDouble() == car.price ? 0 : 2);
      _km.text = car.km.toString();
      _desc.text = car.description ?? '';
      _year = car.year.toString();
      _fuel = car.fuel;
      _trans = car.transmission;
      _color = car.color;
      _engine = car.engine ?? _engine;
      _city = car.city;
      _cond = car.condition == CarCondition.newCar ? 'new' : 'used';
      _existingImages.addAll(car.images);
      _parts = Map<String, PartState>.from(car.bodyParts);
    }
  }

  @override
  void dispose() {
    _save();
    super.dispose();
  }

  Future<void> _restore() async {
    if (widget.car != null) return;
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _brand.text = p.getString('draft_brand') ?? _brand.text;
      _model.text = p.getString('draft_model') ?? _model.text;
      _price.text = p.getString('draft_price') ?? '';
      _km.text = p.getString('draft_km') ?? '';
      _desc.text = p.getString('draft_desc') ?? '';
      _draftAt = p.getString('draft_at') ?? '';
    });
  }

  Future<void> _save() async {
    if (widget.car != null) return;
    final p = await SharedPreferences.getInstance();
    await p.setString('draft_brand', _brand.text);
    await p.setString('draft_model', _model.text);
    await p.setString('draft_price', _price.text);
    await p.setString('draft_km', _km.text);
    await p.setString('draft_desc', _desc.text);
    final now = DateTime.now();
    await p.setString(
        'draft_at', '${now.hour}:${now.minute.toString().padLeft(2, '0')}');
    if (mounted)
      setState(() =>
          _draftAt = '${now.hour}:${now.minute.toString().padLeft(2, '0')}');
  }

  Future<void> _pickPhotos() async {
    try {
      final picked = await ImagePicker().pickMultiImage(
        maxWidth: 1280, imageQuality: 70, // compression before upload
        limit: 15 - _photos.length - _existingImages.length,
      );
      if (!mounted) return;
      setState(() => _photos = [..._photos, ...picked].take(15).toList());
      _save();
    } catch (e) {
      // Gallery/camera unavailable (permission denied, no picker app, ...)
      // must never take the whole wizard down with it.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذّر فتح المعرض: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.car == null ? 'بيع سيارتك' : 'تعديل الإعلان'),
          actions: [
            if (widget.car == null)
              Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: Center(
                      child: Text(_draftAt.isEmpty ? '' : '💾 مسودة $_draftAt',
                          style: const TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.w800)))),
          ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                  child: Container(
                      height: 5,
                      margin: const EdgeInsetsDirectional.only(end: 6),
                      decoration: BoxDecoration(
                          color: i <= _step
                              ? const Color(0xFFFF6B1A)
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4))))
          ]),
        ),
        Expanded(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
              if (_step == 0) ...[
                Row(children: [
                  Expanded(
                      child: TextField(
                          controller: _brand,
                          decoration:
                              const InputDecoration(labelText: 'الماركة *'))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: TextField(
                          controller: _model,
                          decoration:
                              const InputDecoration(labelText: 'الموديل *'))),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                      child: DropdownButtonFormField<String>(
                          value: _year,
                          decoration:
                              const InputDecoration(labelText: 'السنة *'),
                          items: [
                            for (final y in {
                              _year,
                              ...[for (var y = 2025; y >= 1990; y--) '$y']
                            })
                              DropdownMenuItem(value: y, child: Text(y))
                          ],
                          onChanged: (v) => setState(() => _year = v!))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: DropdownButtonFormField<String>(
                          value: _cond,
                          decoration:
                              const InputDecoration(labelText: 'الحالة'),
                          items: const [
                            DropdownMenuItem(
                                value: 'used', child: Text('مستعملة')),
                            DropdownMenuItem(value: 'new', child: Text('جديدة'))
                          ],
                          onChanged: (v) => setState(() => _cond = v!))),
                ]),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                    value: _city,
                    decoration: const InputDecoration(labelText: 'المدينة'),
                    items: {
                      ...[
                        'دمشق',
                        'حلب',
                        'حمص',
                        'اللاذقية',
                        'طرطوس',
                        'حماة',
                        'إدلب',
                        'درعا',
                        'السويداء',
                        'دير الزور',
                        'الحسكة',
                        'القامشلي',
                        'ريف دمشق'
                      ],
                      _city
                    }
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _city = v!)),
              ],
              if (_step == 1) ...[
                Row(children: [
                  Expanded(
                      child: TextField(
                          controller: _price,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'السعر (ليرة سورية جديدة) *'),
                          onChanged: (_) => _save())),
                  const SizedBox(width: 10),
                  Expanded(
                      child: TextField(
                          controller: _km,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'الكيلومترات'),
                          onChanged: (_) => _save())),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                      child: DropdownButtonFormField<String>(
                          value: _fuel,
                          decoration:
                              const InputDecoration(labelText: 'الوقود'),
                          items: {
                            ...['بنزين', 'ديزل', 'كهرباء', 'هجين'],
                            _fuel
                          }
                              .map((c) =>
                                  DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) => setState(() => _fuel = v!))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: DropdownButtonFormField<String>(
                          value: _trans,
                          decoration:
                              const InputDecoration(labelText: 'ناقل الحركة'),
                          items: {
                            ...['أوتوماتيك', 'عادي'],
                            _trans
                          }
                              .map((c) =>
                                  DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) => setState(() => _trans = v!))),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                      child: DropdownButtonFormField<String>(
                          value: _color,
                          decoration: const InputDecoration(labelText: 'اللون'),
                          items: {
                            ...['أبيض', 'أسود', 'فضي', 'أحمر', 'أزرق', 'رمادي'],
                            _color
                          }
                              .map((c) =>
                                  DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) => setState(() => _color = v!))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: DropdownButtonFormField<String>(
                          value: _engine,
                          decoration:
                              const InputDecoration(labelText: 'المحرك'),
                          items: {
                            ...[
                              '1.5L',
                              '1.6L',
                              '2.0L',
                              '2.5L',
                              '3.5L V6',
                              'كهربائي'
                            ],
                            _engine
                          }
                              .map((c) =>
                                  DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) => setState(() => _engine = v!))),
                ]),
                const SizedBox(height: 12),
                TextField(
                    controller: _desc,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        labelText: 'الوصف',
                        hintText: 'حالة السيارة، الصيانة، سبب البيع...'),
                    onChanged: (_) => _save()),
              ],
              if (_step == 2) ...[
                Text(
                    'حتى 15 صورة · تُضغط تلقائياً (1280px · جودة 70) قبل الرفع إلى Supabase Storage · الصورة الأولى هي الغلاف',
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                const SizedBox(height: 12),
                GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8),
                    itemCount: _existingImages.length + _photos.length + 1,
                    itemBuilder: (_, i) {
                      final total = _existingImages.length + _photos.length;
                      if (i == total) {
                        return InkWell(
                            onTap: total < 15 ? _pickPhotos : null,
                            child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.grey.shade400,
                                        width: 1.5),
                                    borderRadius: BorderRadius.circular(14)),
                                child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('+',
                                          style: TextStyle(
                                              fontSize: 26,
                                              color: Color(0xFFFF6B1A),
                                              fontWeight: FontWeight.w900)),
                                      Text('إضافة صورة',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700))
                                    ])));
                      }
                      final isExisting = i < _existingImages.length;
                      final localIndex = i - _existingImages.length;
                      return Stack(children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: isExisting
                                ? Image.network(_existingImages[i],
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                    errorBuilder: (ctx, err, st) =>
                                        const ColoredBox(
                                            color: Color(0xFFDCE7F5)))
                                : Image.file(File(_photos[localIndex].path),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                    errorBuilder: (ctx, err, st) =>
                                        const ColoredBox(
                                            color: Color(0xFFDCE7F5)))),
                        if (i == 0)
                          const PositionedDirectional(
                              bottom: 5,
                              start: 5,
                              child: Chip(
                                  label: Text('غلاف'),
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor: Color(0xFFFF6B1A),
                                  labelStyle: TextStyle(
                                      color: Colors.white, fontSize: 10))),
                        PositionedDirectional(
                            top: 4,
                            end: 4,
                            child: IconButton.filled(
                                style: IconButton.styleFrom(
                                    backgroundColor: Colors.black54),
                                icon: const Icon(Icons.close,
                                    size: 16, color: Colors.white),
                                onPressed: () => setState(() {
                                      if (isExisting) {
                                        _existingImages.removeAt(i);
                                      } else {
                                        _photos.removeAt(localIndex);
                                      }
                                    }))),
                      ]);
                    }),
                const SizedBox(height: 8),
                Text('${_existingImages.length + _photos.length} / 15 صورة',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
              if (_step == 3) ...[
                const Text(
                    'انقر كل قطعة في الرسم لتحديد حالتها — هذا يبني ثقة المشتري ويسرّع البيع:',
                    style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 12),
                BodyDiagram(
                    parts: _parts,
                    interactive: true,
                    onChanged: (p) {
                      setState(() => _parts = p);
                      _save();
                    }),
              ],
            ])),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Row(children: [
              if (_step > 0)
                Expanded(
                    child: OutlinedButton(
                        onPressed: () => setState(() => _step--),
                        child: const Text('رجوع'))),
              if (_step > 0) const SizedBox(width: 10),
              Expanded(
                  child: FilledButton(
                onPressed: _step < 3
                    ? () {
                        _save();
                        setState(() => _step++);
                      }
                    : _publish,
                child: Text(_saving
                    ? 'جارٍ الحفظ…'
                    : _step < 3
                        ? 'التالي ←'
                        : widget.car == null
                            ? '🚀 نشر الإعلان'
                            : 'حفظ التعديلات'),
              )),
            ]),
          ),
        ),
      ]),
    );
  }

  Future<void> _publish() async {
    final price = double.tryParse(_price.text.trim());
    if (_brand.text.trim().isEmpty ||
        _model.text.trim().isEmpty ||
        price == null ||
        price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('يرجى إدخال الماركة والموديل وسعر صحيح قبل النشر')),
      );
      setState(() => _step = 0);
      return;
    }
    final original = widget.car;
    if (original != null) {
      setState(() => _saving = true);
      try {
        final updated = original.copyWith(
          brandName: _brand.text.trim(),
          modelName: _model.text.trim(),
          year: int.tryParse(_year) ?? original.year,
          price: price,
          km: int.tryParse(_km.text.trim()) ?? 0,
          condition: _cond == 'new' ? CarCondition.newCar : CarCondition.used,
          fuel: _fuel,
          transmission: _trans,
          city: _city,
          color: _color,
          engine: _engine,
          images: List<String>.from(_existingImages),
          bodyParts: Map<String, PartState>.from(_parts),
          description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
        );
        await const CarListingRepository().update(
          original,
          updated,
          newPhotoPaths: _photos.map((photo) => photo.path).toList(),
        );
        ref.invalidate(myCarsProvider);
        ref.invalidate(carsProvider);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حفظ تعديلات الإعلان')));
        context.pop();
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('تعذّر حفظ التعديلات: $error')));
        }
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      return;
    }
    final p = await SharedPreferences.getInstance();
    await p.remove('draft_brand');
    await p.remove('draft_price');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            '🎉 تم إرسال إعلانك! هو الآن قيد المراجعة وسيظهر خلال ساعات')));
    context.go('/');
  }
}
