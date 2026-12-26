import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../features/cars/car_model.dart';
import '../config/app_config.dart';
import '../providers.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Large-photo car card with favorite + compare actions.
class CarCard extends ConsumerWidget {
  const CarCard({super.key, required this.car, this.onTap});
  final Car car;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favoritesProvider);
    final compare = ref.watch(compareProvider);
    final isFav = favs.contains(car.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: car.images.isEmpty
                      ? const ColoredBox(color: Color(0xFFDCE7F5))
                      : CachedNetworkImage(
                          imageUrl: car.images.first, fit: BoxFit.cover,
                          placeholder: (ctx, err) => const ColoredBox(color: Color(0xFFEEF2F8)),
                          errorWidget: (ctx, err, st) => const ColoredBox(color: Color(0xFFDCE7F5)),
                        ),
                ),
                PositionedDirectional(
                  top: 8, start: 8,
                  child: Chip(
                    label: Text(car.isFeatured ? '⭐ مميز' : car.condition == CarCondition.newCar ? 'جديدة' : 'مستعملة'),
                    backgroundColor: car.isFeatured ? AppColors.orange : AppColors.navy,
                    labelStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                PositionedDirectional(
                  top: 6, end: 6,
                  child: IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: .92)),
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? AppColors.danger : Colors.grey),
                    onPressed: () => ref.read(favoritesProvider.notifier).state =
                        {...favs}..toggle(car.id),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${car.brandName} ${car.modelName} ${car.trim ?? ''} · ${car.year}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(Formatters.price(car.price), style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.w900, fontSize: 16)),
                  Text('≈ ${Formatters.price(car.price / AppConfig.usdToLocalRate, usd: true)}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 4, children: [
                    _mini('${Formatters.km(car.km)}'),
                    _mini(car.fuel),
                    _mini('📍 ${car.city}'),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: OutlinedButton(
                      onPressed: () => ref.read(favoritesProvider.notifier).state = {...favs}..toggle(car.id),
                      child: Text(isFav ? '♥ بالمفضلة' : '♡ مفضلة'),
                    )),
                    const SizedBox(width: 8),
                    Expanded(child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
                      onPressed: () {
                        final s = {...compare};
                        if (s.contains(car.id)) { s.remove(car.id); }
                        else if (s.length < 3) { s.add(car.id); }
                        ref.read(compareProvider.notifier).state = s;
                      },
                      child: Text(compare.contains(car.id) ? '✓ للمقارنة' : '⚖️ قارن'),
                    )),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mini(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: const Color(0xFFF0F3F9), borderRadius: BorderRadius.circular(8)),
        child: Text(t, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
      );
}

extension _Toggle on Set<String> {
  void toggle(String v) => contains(v) ? remove(v) : add(v);
}

/// Skeleton loading card.
class CarCardSkeleton extends StatelessWidget {
  const CarCardSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
        baseColor: const Color(0xFFE8EDF5), highlightColor: const Color(0xFFF6F9FC),
        child: Card(child: SizedBox(height: 230, child: Column(children: [
          Expanded(child: Container(color: Colors.white)),
          const Padding(padding: EdgeInsets.all(12), child: Column(children: [
            SizedBox(height: 12, child: ColoredBox(color: Colors.white)),
            SizedBox(height: 10, child: ColoredBox(color: Colors.white)),
          ])),
        ]))),
      );
}

/// Empty / error / offline states.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({super.key, required this.icon, required this.title, this.message, this.actionLabel, this.onAction});
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(message!, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ]),
        ),
      );
}

/// Interactive body-condition diagram: tap a panel to cycle
/// أصلي → رشّ → معجون → مبدّل (in the sell flow) or just view (details).
class BodyDiagram extends StatefulWidget {
  const BodyDiagram({super.key, required this.parts, this.onChanged, this.interactive = false});
  final Map<String, PartState> parts;
  final ValueChanged<Map<String, PartState>>? onChanged;
  final bool interactive;

  @override
  State<BodyDiagram> createState() => _BodyDiagramState();
}

class _BodyDiagramState extends State<BodyDiagram> {
  String? _selected;
  static const _rects = <String, Rect>{
    'hood': Rect.fromLTWH(18, 96, 52, 20), 'roof': Rect.fromLTWH(88, 48, 64, 18),
    'trunk': Rect.fromLTWH(196, 84, 50, 20), 'frontDoor': Rect.fromLTWH(92, 70, 26, 30),
    'rearDoor': Rect.fromLTWH(120, 70, 26, 30), 'frontFender': Rect.fromLTWH(62, 88, 28, 22),
    'rearFender': Rect.fromLTWH(168, 84, 28, 22), 'frontBumper': Rect.fromLTWH(6, 108, 34, 16),
    'rearBumper': Rect.fromLTWH(222, 102, 36, 16), 'mirror': Rect.fromLTWH(84, 64, 10, 10),
  };
  static const _colors = {
    PartState.original: AppColors.partOriginal,
    PartState.painted: AppColors.partPainted,
    PartState.putty: AppColors.partPutty,
    PartState.replaced: AppColors.partReplaced,
  };

  void _tap(String id) {
    setState(() => _selected = id);
    if (!widget.interactive) return;
    final next = PartState.values[(widget.parts[id]?.index ?? 0) % 4 == 3 ? 0 : (widget.parts[id]?.index ?? 0) + 1];
    widget.onChanged?.call({...widget.parts, id: next});
  }

  @override
  Widget build(BuildContext context) {
    final sel = _selected;
    final selState = sel == null ? null : widget.parts[sel];
    return Column(children: [
      Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: const Color(0xFFEEF3FA)),
        child: AspectRatio(
          aspectRatio: 264 / 140,
          child: CustomPaint(
            painter: _CarPainter(_rects, widget.parts, _colors, _selected),
            child: GestureDetector(
              onTapDown: (d) {
                final box = context.findRenderObject() as RenderBox;
                final p = box.globalToLocal(d.globalPosition);
                final size = box.size;
                final x = p.dx / size.width * 264, y = p.dy / size.height * 140;
                for (final e in _rects.entries) {
                  if (e.value.contains(Offset(x, y))) { _tap(e.key); break; }
                }
              },
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 6, children: [
        for (final s in PartState.values)
          Chip(avatar: CircleAvatar(backgroundColor: _colors[s], radius: 6), label: Text(s.ar)),
      ]),
      const SizedBox(height: 6),
      Text(
        sel == null ? 'انقر أي قطعة في الرسم لعرض حالتها' : '${BodyParts.labelsAr[sel]} — ${selState?.ar ?? ''}',
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
    ]);
  }
}

class _CarPainter extends CustomPainter {
  _CarPainter(this.rects, this.parts, this.colors, this.selected);
  final Map<String, Rect> rects;
  final Map<String, PartState> parts;
  final Map<PartState, Color> colors;
  final String? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 264, sy = size.height / 140;
    Offset o(double x, double y) => Offset(x * sx, y * sy);
    // body silhouette
    final body = Path()
      ..moveTo(14 * sx, 108 * sy)..lineTo(40 * sx, 108 * sy)..lineTo(58 * sx, 84 * sy)
      ..lineTo(92 * sx, 66 * sy)..lineTo(150 * sx, 62 * sy)..lineTo(182 * sx, 78 * sy)
      ..lineTo(208 * sx, 88 * sy)..lineTo(250 * sx, 96 * sy)..lineTo(254 * sx, 112 * sy)
      ..lineTo(214 * sx, 116 * sy)..lineTo(196 * sx, 116 * sy)
      ..arcToPoint(o(156, 116), radius: Radius.elliptical(20 * sx, 20 * sy), clockwise: false)
      ..lineTo(106 * sx, 116 * sy)
      ..arcToPoint(o(66, 116), radius: Radius.elliptical(20 * sx, 20 * sy), clockwise: false)
      ..lineTo(44 * sx, 116 * sy)..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFB9CBE4)..style = PaintingStyle.fill);
    canvas.drawPath(body, Paint()..color = AppColors.navy..style = PaintingStyle.stroke..strokeWidth = 1.6);
    // wheels
    for (final cx in [86.0, 176.0]) {
      canvas.drawCircle(o(cx, 116), 17 * sx, Paint()..color = AppColors.navy);
      canvas.drawCircle(o(cx, 116), 8 * sx, Paint()..color = const Color(0xFF8FA6C4));
    }
    // panels
    rects.forEach((id, r) {
      final color = colors[parts[id] ?? PartState.original]!;
      final rect = Rect.fromLTWH(r.left * sx, r.top * sy, r.width * sx, r.height * sy);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          Paint()..color = color.withValues(alpha: .85));
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          Paint()..color = id == selected ? Colors.white : AppColors.navy
            ..style = PaintingStyle.stroke..strokeWidth = id == selected ? 2.4 : 1.2);
    });
  }

  @override
  bool shouldRepaint(covariant _CarPainter old) =>
      old.parts != parts || old.selected != selected;
}
