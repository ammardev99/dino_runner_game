import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';

class PreloadScene extends FlameGame {
  final ValueNotifier<double> progress = ValueNotifier<double>(0.0);
  final ValueNotifier<bool> hasSpriteSheet = ValueNotifier<bool>(false);
  final double durationSeconds;
  final VoidCallback onComplete;

  double _progress = 0.0;
  bool _done = false;
  SpriteAnimationComponent? _dino;
  late _TrackPainterComponent _track;

  PreloadScene({required this.durationSeconds, required this.onComplete});

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    _track = _TrackPainterComponent(progress: progress)
      ..size = size.clone()
      ..position = Vector2.zero();
    add(_track);

    try {
      final image = await images.load('DinoSprites_tard.png');
      final spriteSheet = SpriteAnimation.fromFrameData(
        image,
        SpriteAnimationData.sequenced(
          amount: 6,
          stepTime: 0.08,
          textureSize: Vector2.all(24),
        ),
      );
      _dino = SpriteAnimationComponent(
        animation: spriteSheet,
        size: Vector2.all(46),
        anchor: Anchor.bottomCenter,
      );
      add(_dino!);
      hasSpriteSheet.value = true;
    } catch (_) {
      hasSpriteSheet.value = false;
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) {
      _track.size = size.clone();
    }
  }

  /// Slows down smoothly near 25%, 50%, 75%, and 100% checkpoints while
  /// keeping average total time close to [durationSeconds].
  double _checkpointSpeedScale(double p) {
    const checkpoints = [0.25, 0.50, 0.75, 1.00];
    const window = 0.055; // +/-5.5% around each quarter mark
    const minScale = 0.28; // ~72% slowdown right on the checkpoint

    double factor = 1.0;
    for (final cp in checkpoints) {
      final dist = (p - cp).abs();
      if (dist < window) {
        final t = dist / window;
        final smooth = t * t * (3 - 2 * t);
        final dip = minScale + (1.0 - minScale) * smooth;
        if (dip < factor) factor = dip;
      }
    }
    return factor;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_done || size.x <= 0 || size.y <= 0) return;

    _track.size = size.clone();

    final baseRate = 1.0 / max(0.2, durationSeconds);
    final speedScale = _checkpointSpeedScale(_progress);
    // ~1.18x cruise boost compensates for the dips at 25/50/75/100%.
    _progress = (_progress + dt * baseRate * speedScale * 1.18).clamp(0.0, 1.0);
    progress.value = _progress;

    final trackWidth = max(1.0, size.x);
    final barY = size.y - 0; // higher number = closer to top, lower = closer to bottom
    final tipX = trackWidth * _progress;

    final hop = sin(_progress * pi * 6).abs() * 5.0; // bounce height (px)
    const liftPx = 2.0; // extra upward offset (px)
    _dino?.position = Vector2(tipX, barY - hop - liftPx);


    if (_progress >= 1.0) {
      _done = true;
      onComplete();
    }
  }
}

class _TrackPainterComponent extends PositionComponent {
  final ValueNotifier<double> progress;
  double _scroll = 0;

  _TrackPainterComponent({required this.progress});

  @override
  void update(double dt) {
    super.update(dt);
    final p = progress.value;
    const checkpoints = [0.25, 0.50, 0.75, 1.00];
    double scrollScale = 1.0;
    for (final cp in checkpoints) {
      final dist = (p - cp).abs();
      if (dist < 0.055) {
        scrollScale = min(scrollScale, 0.35);
      }
    }
    _scroll = (_scroll + dt * 140 * scrollScale) % 24;
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    if (w <= 24 || h <= 26) return;

    final p = progress.value.clamp(0.0, 1.0);
    const left = 0.0;
    final width = w;
    const barHeight = 12.0;
    final top = h - 10 - barHeight;


    final trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, width, barHeight),
      const Radius.circular(999),
    );

    canvas.drawRRect(trackRect, Paint()..color = const Color(0x33FFFFFF));

    final fillWidth = width * p;
    if (fillWidth > 0) {
      final fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, fillWidth, barHeight),
        const Radius.circular(999),
      );
      canvas.drawRRect(
        fillRect,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF22C55E), Color(0xFF86EFAC)],
          ).createShader(Rect.fromLTWH(left, top, width, barHeight)),
      );
    }
  }
}
