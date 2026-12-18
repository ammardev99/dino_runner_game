import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'dino.dart';

class LifePickup extends PositionComponent with CollisionCallbacks {
  final double speed;
  final void Function(LifePickup pickup) onCollected;

  double _time = 0;
  late final double _baseY;

  LifePickup({
    required Vector2 position,
    required this.speed,
    required this.onCollected,
  }) : super(position: position, size: Vector2.all(14), anchor: Anchor.center) {
    _baseY = position.y;
  }

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    x -= speed * dt;
    y = _baseY + sin(_time * 6) * 2.5;

    if (x < -size.x) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Dino) {
      onCollected(this);
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;

    // Vector heart path scaled to component size.
    final heart = Path()
      ..moveTo(w * 0.5, h * 0.88)
      ..cubicTo(w * 0.1, h * 0.62, w * 0.02, h * 0.28, w * 0.27, h * 0.16)
      ..cubicTo(w * 0.40, h * 0.10, w * 0.48, h * 0.20, w * 0.5, h * 0.30)
      ..cubicTo(w * 0.52, h * 0.20, w * 0.60, h * 0.10, w * 0.73, h * 0.16)
      ..cubicTo(w * 0.98, h * 0.28, w * 0.90, h * 0.62, w * 0.5, h * 0.88)
      ..close();

    canvas.drawPath(heart, Paint()..color = Colors.redAccent);
  }
}
