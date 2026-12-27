import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_config.dart';
import 'car_painter.dart';

/// Animated welcome (splash) screen.
///
/// A metallic-orange crossover (drawn crisply by [SplashCarPainter], with
/// wheels that rotate in sync with its speed) drifts in from the left with
/// an engine sound layered under the tire-skid, speed lines and tire
/// smoke, then settles in the centre as the brand text is revealed. The
/// app then continues automatically to the home screen. Tap anywhere
/// (or "تخطي") to skip.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _driveDuration = Duration(milliseconds: 2600);
  static const _settleDuration = Duration(milliseconds: 900);

  late final AnimationController _drive;
  late final AnimationController _smoke;
  late final AnimationController _fade;
  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _enginePlayer = AudioPlayer();
  bool _navigated = false;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _drive = AnimationController(vsync: this, duration: _driveDuration);
    _smoke = AnimationController(vsync: this, duration: _driveDuration);
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    // Engine + tire-skid sounds while the car slides in. Never let an
    // audio failure crash the splash: the animation must always continue.
    unawaited(_playSounds());

    _drive.forward();
    _smoke.forward();
    // Reveal the brand text shortly after the car starts moving.
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _fade.forward();
    });

    _navTimer = Timer(_driveDuration + _settleDuration, _goHome);
  }

  Future<void> _playSounds() async {
    // Engine bed (3.5s, matched to the whole splash timeline) under the
    // skid scream. The engine is generated loud, so it runs quieter.
    try {
      await _enginePlayer.setReleaseMode(ReleaseMode.stop);
      await _enginePlayer.setVolume(0.35);
      unawaited(
        _enginePlayer.play(AssetSource('sounds/engine.wav')),
      );
    } catch (_) {
      // Audio is decorative here; ignore any playback failure.
    }
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.play(AssetSource('sounds/tire_skid.wav'));
    } catch (_) {
      // Audio is decorative here; ignore any playback failure.
    }
  }

  void _stopSounds() {
    unawaited(_player.stop().catchError((_) {}));
    unawaited(_enginePlayer.stop().catchError((_) {}));
  }

  Future<void> _goHome() async {
    if (_navigated || !mounted) return;
    _navigated = true;
    _navTimer?.cancel();
    // Stop the sounds in the background only: navigation must never
    // depend on the audio plugin completing (or not throwing/hanging).
    _stopSounds();
    if (!mounted) return;
    context.go('/');
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _drive.dispose();
    _smoke.dispose();
    _fade.dispose();
    _stopSounds();
    unawaited(_player.dispose());
    unawaited(_enginePlayer.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final roadBottom = size.height * 0.23;
    return GestureDetector(
      onTap: _goHome,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0C4A32), Color(0xFF0A5C2E), Color(0xFF03231A)],
              stops: [0.0, 0.45, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // ── Ambient glows ────────────────────────────────────────
              Positioned(
                top: -90,
                right: -70,
                child: _glowBall(240, Colors.white.withValues(alpha: 0.10)),
              ),
              Positioned(
                bottom: size.height * 0.30,
                left: -90,
                child: _glowBall(270, Colors.white.withValues(alpha: 0.06)),
              ),
              // Warm halo behind the car so it pops off the backdrop.
              Positioned(
                left: 0,
                right: 0,
                bottom: roadBottom - 40,
                child: Center(
                  child: Container(
                    width: size.width * 0.95,
                    height: size.width * 0.42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFFF6B1A).withValues(alpha: 0.20),
                          const Color(0xFFFF6B1A).withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ── Road + car + smoke + speed lines (one animation) ─────
              AnimatedBuilder(
                animation: Listenable.merge([_drive, _smoke]),
                builder: (context, _) {
                  final t = _drive.value;
                  final eased = Curves.easeOutCubic.transform(t);
                  final carW = size.width * 0.88;
                  final carH = carW * (200 / 440);
                  // From off-screen left to the centre, decelerating.
                  final x = -carW - 24 + eased * (size.width / 2 + 24);
                  // Drift pose: nose dips, body yaws, slight bounce —
                  // all easing away as the car settles.
                  final yaw = (1 - eased) * 0.14;
                  final dip = (1 - eased) * 0.045;
                  final bounce = math.sin(t * math.pi * 6) * (1 - eased) * 3;
                  // Wheels spin with the car's speed (fast → settled).
                  final wheelAngle = eased * 15.0;
                  final speedOpacity = (1 - eased).clamp(0.0, 1.0);

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: roadBottom,
                        child: _Road(dashShift: eased * 1400),
                      ),
                      // Speed streaks trailing behind the car.
                      if (speedOpacity > 0.02)
                        Positioned(
                          left: math.max(x - carW * 0.28, -40),
                          bottom: roadBottom + carH * 0.42,
                          child: _SpeedLines(opacity: speedOpacity),
                        ),
                      Positioned(
                        left: x,
                        bottom: roadBottom + 16 + bounce,
                        width: carW,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Transform.rotate(
                              angle: dip,
                              child: Transform(
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.0012)
                                  ..rotateY(-yaw),
                                alignment: Alignment.center,
                                child: SizedBox(
                                  width: carW,
                                  height: carH,
                                  child: CustomPaint(
                                    painter: SplashCarPainter(
                                      wheelAngle: wheelAngle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Tire smoke trailing from the rear wheel.
                            Positioned(
                              left: carW * 0.12,
                              bottom: -6,
                              child: _Smoke(t: _smoke.value),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),

              // ── Brand text (fades + rises in as the car settles) ─────
              Positioned(
                top: size.height * 0.11,
                left: 24,
                right: 24,
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _fade,
                    curve: Curves.easeOut,
                  ),
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.18),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(parent: _fade, curve: Curves.easeOut),
                    ),
                    child: Column(
                      children: [
                        // Small pill badge above the title.
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B1A),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Text(
                            'STORE CAR',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppConfig.appNameAr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(
                                color: Colors.black38,
                                blurRadius: 16,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppConfig.appNameEn,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Accent divider.
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 44,
                              height: 3,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 14,
                              height: 14,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF6B1A),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 44,
                              height: 3,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppConfig.taglineAr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Skip button
              Positioned(
                top: MediaQuery.paddingOf(context).top + 12,
                left: 16,
                child: TextButton.icon(
                  onPressed: _goHome,
                  icon: const Icon(Icons.skip_next, color: Colors.white),
                  label: const Text(
                    'تخطي',
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ),
              ),

              // ── Loading bar tied to the drive progress ───────────────
              Positioned(
                bottom: 52,
                left: 0,
                right: 0,
                child: AnimatedBuilder(
                  animation: _drive,
                  builder: (context, _) => _LoadingBar(progress: _drive.value),
                ),
              ),
              // Footer brand line
              Positioned(
                bottom: 18,
                left: 0,
                right: 0,
                child: Text(
                  '${AppConfig.appNameAr} • ${AppConfig.appNameEn}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.45),
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glowBall(double d, Color c) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c),
      );
}

/// Asphalt band the car drives on. The centre dashes scroll with
/// [dashShift] so the road itself conveys speed, then settles.
class _Road extends StatelessWidget {
  const _Road({required this.dashShift});
  final double dashShift;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: const BoxDecoration(
        color: Color(0xFF1E272E),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: ClipRect(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 2,
              color: Colors.white.withValues(alpha: 0.55),
            ),
            const Spacer(),
            // Scrolling dashes (shifted by the drive progress).
            Transform.translate(
              offset: Offset(-(dashShift % 76), 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  14,
                  (_) => Container(
                    width: 38,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFC53D).withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

/// Horizontal speed streaks emitted behind the car while it is moving.
class _SpeedLines extends StatelessWidget {
  const _SpeedLines({required this.opacity});
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: 150,
        height: 90,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _streak(90, 0.85),
            const SizedBox(height: 12),
            _streak(130, 1.0),
            const SizedBox(height: 12),
            _streak(70, 0.7),
          ],
        ),
      ),
    );
  }

  Widget _streak(double w, double strength) {
    return Container(
      width: w,
      height: 4,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.55 * opacity * strength),
          ],
        ),
      ),
    );
  }
}

/// Puffs of tire smoke emitted from the rear wheel while drifting.
class _Smoke extends StatelessWidget {
  const _Smoke({required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    // Visible mainly during the first 75% of the drift, then fades out.
    final intensity = t < 0.75 ? 1.0 : (1 - (t - 0.75) / 0.25);
    if (intensity <= 0) return const SizedBox.shrink();
    return IgnorePointer(
      child: SizedBox(
        width: 120,
        height: 80,
        child: Stack(
          clipBehavior: Clip.none,
          children: List.generate(7, (i) {
            final phase = (t * 1.6 + i / 7) % 1.0;
            final puffSize = 14 + phase * 46;
            final dx = -phase * 90;
            final dy = -phase * 22;
            final alpha = (1 - phase) * 0.42 * intensity;
            return Positioned(
              left: dx,
              bottom: dy,
              child: Container(
                width: puffSize,
                height: puffSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: alpha.clamp(0, 1)),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// Slim progress bar that fills with the drive animation, with a small
/// "loading" caption beneath it.
class _LoadingBar extends StatelessWidget {
  const _LoadingBar({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    return Column(
      children: [
        Container(
          width: 170,
          height: 5,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Align(
            alignment: Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: value,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFA03D), Color(0xFFFF6B1A)],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'جاري التحميل…',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
