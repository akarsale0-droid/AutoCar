import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../core/diag/diag_markers.dart';

/// Splash screen ported from the provided HTML design.
///
/// Solid navy background with only two elements, centred: a white
/// line-art luxury sedan rendered as vector layers (body SVG under two
/// independently rotating wheel SVGs — Flutter's equivalent of an
/// animated Vector Drawable, so transforms run on the compositor layer
/// without repainting paths every frame) that drives in from the right,
/// overshoots, drifts (tail swings out, counter-steers back) and settles
/// with a small suspension bounce — followed by the "Store Car" wordmark
/// appearing letter by letter. A synthesized drift sound (engine revs,
/// tire screech and wind whoosh in one track) plays underneath.
///
/// The app then continues automatically to the home screen. Tap anywhere
/// to skip.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _navy = Color(0xFF0A0A6E);

  // Matches the reference: 3.2s drive-in, then ~0.9s settle before home.
  static const _driveDuration = Duration(milliseconds: 3200);
  static const _settleDuration = Duration(milliseconds: 900);

  late final AnimationController _drive;
  // Created lazily inside the try block of _playDriftSound: constructing
  // the platform player must never be able to throw during the first frame.
  AudioPlayer? _player;
  // Vector loaders are cached by flutter_svg: the SVG is parsed once,
  // then every frame only replays the cached vectors under transforms.
  static const _carBodyLoader =
      SvgAssetLoader('assets/images/splash_car_body.svg');
  static const _wheelLoader = SvgAssetLoader('assets/images/splash_wheel.svg');
  bool _navigated = false;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    // Diagnostic build: reaching here proves the first Flutter frame ran.
    unawaited(DiagMarkers.mark('splash-initState'));
    _drive = AnimationController(vsync: this, duration: _driveDuration);

    // Drift sound (engine + screech + wind, 4.4s) matched to the whole
    // sequence. Decorative only: never let audio failure crash the splash.
    unawaited(_playDriftSound());

    _drive.forward();
    _navTimer = Timer(_driveDuration + _settleDuration, _goHome);
  }

  Future<void> _playDriftSound() async {
    try {
      final player = _player ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.play(AssetSource('sounds/drift.wav'));
    } catch (_) {
      // Audio is decorative here; ignore any playback failure.
    }
  }

  void _stopSound() {
    final player = _player;
    if (player == null) return;
    unawaited(player.stop().catchError((_) {}));
  }

  Future<void> _goHome() async {
    if (_navigated || !mounted) return;
    _navigated = true;
    _navTimer?.cancel();
    // Stop the sound in the background only: navigation must never depend
    // on the audio plugin completing (or not throwing/hanging).
    _stopSound();
    if (!mounted) return;
    context.go('/');
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _drive.dispose();
    _stopSound();
    final player = _player;
    if (player != null) unawaited(player.dispose());
    super.dispose();
  }

  /// Drive-in keyframes ported from the reference CSS (percentages of the
  /// 3.2s animation, offsets in vw relative to screen width). The car
  /// starts off-screen right (front points left), overshoots past centre
  /// at 34%, drifts with a tail swing at 46%, counter-steers back, then
  /// settles with a suspension bounce.
  ({double x, double y, double rot}) _poseAt(double t) {
    // (progress, x in vw, y in px, rotation in degrees)
    const keys = <(double, double, double, double)>[
      (0.00, 125.0, 0.0, 0.0),
      (0.18, 52.0, -4.0, -0.6),
      (0.34, -7.0, 2.0, 1.1),
      (0.46, -11.0, -3.0, -3.4),
      (0.58, -4.0, 3.0, 2.2),
      (0.70, 1.6, -5.0, -1.0),
      (0.80, 0.0, 4.0, 0.4),
      (0.88, 0.0, -3.0, 0.0),
      (0.94, 0.0, 2.0, 0.0),
      (1.00, 0.0, 0.0, 0.0),
    ];
    if (t <= keys.first.$1) {
      final k = keys.first;
      return (x: k.$2, y: k.$3, rot: k.$4);
    }
    for (var i = 0; i < keys.length - 1; i++) {
      final a = keys[i];
      final b = keys[i + 1];
      if (t >= a.$1 && t <= b.$1) {
        final f = (t - a.$1) / (b.$1 - a.$1);
        final e = f * f * (3 - 2 * f); // smoothstep between keyframes
        return (
          x: a.$2 + (b.$2 - a.$2) * e,
          y: a.$3 + (b.$3 - a.$3) * e,
          rot: a.$4 + (b.$4 - a.$4) * e,
        );
      }
    }
    final k = keys.last;
    return (x: k.$2, y: k.$3, rot: k.$4);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final vw = size.width / 100.0;
    // Reference stage: min(73vw, 475px) wide, centred.
    final stageW = math.min(size.width * 0.73, 475.0);
    final carH = stageW * (360 / 900);
    // Wheel centres/sizes in the 900x360 design space (wheels r=60).
    final wheelD = stageW * (120 / 900);

    return GestureDetector(
      onTap: _goHome,
      child: Scaffold(
        backgroundColor: _navy,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: stageW,
                  height: carH,
                  child: AnimatedBuilder(
                    animation: _drive,
                    builder: (context, _) {
                      final t = _drive.value;
                      final pose = _poseAt(t);
                      // Wheels spin fast while moving, easing to a stop
                      // (reference: 7 turns over the drive, linear).
                      final wheelAngle = -t * 7 * 2 * math.pi;
                      return Transform.translate(
                        offset: Offset(pose.x * vw, pose.y),
                        child: Transform.rotate(
                          angle: pose.rot * math.pi / 180,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Rotating wheels (under the body layer).
                              _wheelAt(stageW, carH, wheelD, 210, wheelAngle),
                              _wheelAt(stageW, carH, wheelD, 690, wheelAngle),
                              // Body vector layer on top.
                              Positioned.fill(
                                child: SvgPicture(
                                  _carBodyLoader,
                                  width: stageW,
                                  height: carH,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedBuilder(
                  animation: _drive,
                  builder: (context, _) =>
                      _AnimatedWordmark(progress: _drive.value),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// One spinning wheel layer centred at design x=[cx] (centre y=278/360).
  Widget _wheelAt(
    double stageW,
    double carH,
    double wheelD,
    double cx,
    double wheelAngle,
  ) {
    final left = stageW * (cx / 900) - wheelD / 2;
    final top = carH * (278 / 360) - wheelD / 2;
    return Positioned(
      left: left,
      top: top,
      width: wheelD,
      height: wheelD,
      child: Transform.rotate(
        angle: wheelAngle,
        child: SvgPicture(
          _wheelLoader,
          width: wheelD,
          height: wheelD,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// "Store Car" wordmark: each letter rises 26px and fades in with a slight
/// overshoot, staggered by 55ms starting at 450ms (reference timing).
/// Rendered LTR as a single brand string.
class _AnimatedWordmark extends StatelessWidget {
  const _AnimatedWordmark({required this.progress});

  /// Drive animation progress (0..1 over 3.2s).
  final double progress;

  static const _text = 'Store Car';
  static const _startMs = 450.0;
  static const _staggerMs = 55.0;
  static const _letterMs = 600.0;
  static const _driveMs = 3200.0;

  @override
  Widget build(BuildContext context) {
    final elapsedMs = progress * _driveMs;
    final screenW = MediaQuery.sizeOf(context).width;
    final fontSize = (screenW * 0.11).clamp(36.0, 68.0);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Semantics(
        label: _text,
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < _text.length; i++)
                _letter(i, elapsedMs, fontSize),
            ],
          ),
        ),
      ),
    );
  }

  Widget _letter(int i, double elapsedMs, double fontSize) {
    if (_text[i] == ' ') return SizedBox(width: fontSize * 0.32);
    final start = _startMs + i * _staggerMs;
    final raw = ((elapsedMs - start) / _letterMs).clamp(0.0, 1.0);
    // easeOutBack approximation (CSS cubic-bezier(.2,1.4,.35,1) overshoot).
    const c1 = 1.70158;
    const c3 = c1 + 1;
    final eased = raw <= 0
        ? 0.0
        : raw >= 1
            ? 1.0
            : 1 + c3 * math.pow(raw - 1, 3) + c1 * math.pow(raw - 1, 2);
    final dy = (1 - eased.clamp(0.0, 1.05)) * 26;
    return Transform.translate(
      offset: Offset(0, dy),
      child: Opacity(
        opacity: eased.clamp(0.0, 1.0),
        child: Text(
          _text[i],
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.05 * fontSize / 10,
            height: 1.05,
          ),
        ),
      ),
    );
  }
}
