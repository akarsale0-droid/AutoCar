import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_config.dart';
import 'car_painter.dart';

/// Animated welcome (splash) screen.
///
/// A green gradient backdrop, an orange car drifts in from the left to the
/// centre of the screen with a tire-skid sound and smoke puffs, then the app
/// automatically continues to the home screen. Tap anywhere (or "تخطي") to
/// skip the animation.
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
  bool _navigated = false;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _drive = AnimationController(vsync: this, duration: _driveDuration);
    _smoke = AnimationController(vsync: this, duration: _driveDuration);
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    // Tire-skid / drift sound while the car slides in. Never let an audio
    // failure crash the splash: the animation must always continue.
    unawaited(_playSkidSound());

    _drive.forward();
    _smoke.forward();
    // Reveal the brand text shortly after the car starts moving.
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _fade.forward();
    });

    _navTimer = Timer(_driveDuration + _settleDuration, _goHome);
  }

  Future<void> _playSkidSound() async {
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.play(AssetSource('sounds/tire_skid.wav'));
    } catch (_) {
      // Audio is decorative here; ignore any playback failure.
    }
  }

  Future<void> _goHome() async {
    if (_navigated || !mounted) return;
    _navigated = true;
    _navTimer?.cancel();
    // Stop the skid sound in the background only: navigation must never
    // depend on the audio plugin completing (or not throwing/hanging).
    unawaited(_player.stop().catchError((_) {}));
    if (!mounted) return;
    context.go('/');
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _drive.dispose();
    _smoke.dispose();
    _fade.dispose();
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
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
              colors: [Color(0xFF0E7A3E), Color(0xFF0A5C2E), Color(0xFF06401F)],
            ),
          ),
          child: Stack(
            children: [
              // Decorative soft circles
              Positioned(
                top: -70,
                right: -60,
                child: _glowBall(220, Colors.white.withValues(alpha: 0.10)),
              ),
              Positioned(
                bottom: 120,
                left: -80,
                child: _glowBall(260, Colors.white.withValues(alpha: 0.07)),
              ),
              // Road band near the bottom
              Positioned(
                left: 0,
                right: 0,
                bottom: size.height * 0.24,
                child: const _Road(),
              ),
              // The drifting car + smoke
              AnimatedBuilder(
                animation: Listenable.merge([_drive, _smoke]),
                builder: (context, _) {
                  final t = _drive.value;
                  final eased = Curves.easeOutCubic.transform(t);
                  final carW = size.width * 0.78;
                  // From off-screen left to the centre, decelerating.
                  final x = -carW - 24 + eased * (size.width / 2 + 24);
                  // Drift pose: nose dips, body yaws, slight bounce.
                  final yaw = (1 - eased) * 0.16;
                  final dip = (1 - eased) * 0.05;
                  final bounce = math.sin(t * math.pi * 6) * (1 - eased) * 3;
                  return Positioned(
                    left: x,
                    bottom: size.height * 0.24 + 14 + bounce,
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
                            child: Image.asset(
                              'assets/images/splash_car.png',
                              width: carW,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  SizedBox(
                                    width: carW,
                                    height: carW * 0.40,
                                    child: const CustomPaint(
                                      painter: SplashCarPainter(),
                                    ),
                                  ),
                            ),
                          ),
                        ),
                        // Tire smoke trailing from the rear wheel.
                        Positioned(
                          left: carW * 0.10,
                          bottom: -6,
                          child: _Smoke(t: _smoke.value),
                        ),
                      ],
                    ),
                  );
                },
              ),
              // Brand text (revealed as the car settles)
              Positioned(
                top: size.height * 0.13,
                left: 0,
                right: 0,
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _fade,
                    curve: Curves.easeOut,
                  ),
                  child: Column(
                    children: [
                      Text(
                        AppConfig.appNameAr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          shadows: [
                            Shadow(
                              color: Colors.black38,
                              blurRadius: 14,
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
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppConfig.taglineAr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 15,
                        ),
                      ),
                    ],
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
              // Loading dots while the intro plays
              Positioned(
                bottom: 44,
                left: 0,
                right: 0,
                child: _LoadingDots(),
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

/// Asphalt band with dashed centre line the car drives on.
class _Road extends StatelessWidget {
  const _Road();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      color: const Color(0xFF263238),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(height: 2, color: Colors.white.withValues(alpha: 0.85)),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              9,
              (_) => Container(
                width: 34,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
          const Spacer(),
        ],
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
          final size = 14 + phase * 46;
          final dx = -phase * 90;
          final dy = -phase * 22;
          final alpha = (1 - phase) * 0.5 * intensity;
          return Positioned(
            left: dx,
            bottom: dy,
            child: Container(
              width: size,
              height: size,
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

class _LoadingDots extends StatefulWidget {
  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            final phase = ((_c.value + i / 3) % 1.0);
            final scale = 0.7 + math.sin(phase * math.pi) * 0.5;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
