import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../dino_game.dart';
import 'dino_component.dart';

/// A single cactus obstacle drawn procedurally.
class CactusComponent extends PositionComponent
    with HasGameRef<DinoGame>, CollisionCallbacks {
  final int variant; // 0=small, 1=tall, 2=cluster

  CactusComponent({required Vector2 position, required this.variant})
      : super(position: position, anchor: Anchor.bottomLeft);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    switch (variant) {
      case 0:
        size = Vector2(28, 60);
      case 1:
        size = Vector2(28, 90);
      case 2:
        size = Vector2(72, 72);
    }
    add(RectangleHitbox(
      size: Vector2(size.x * 0.6, size.y * 0.85),
      position: Vector2(size.x * 0.2, size.y * 0.10),
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= gameRef.gameSpeed * dt;
    if (position.x < -100) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    _drawCactus(canvas, variant);
  }

  void _drawCactus(Canvas canvas, int type) {
    final green = Paint()..color = const Color(0xFF2D6A2D);
    final dark = Paint()..color = const Color(0xFF1E4F1E);

    switch (type) {
      case 0: // small single
        _drawStem(canvas, green, dark, 8, 0, 60, false);
      case 1: // tall single
        _drawStem(canvas, green, dark, 8, 0, 90, true);
      case 2: // cluster of three
        _drawStem(canvas, green, dark, 8, 0, 72, true);
        _drawStem(canvas, green, dark, 7, 22, 56, false);
        _drawStem(canvas, green, dark, 7, 44, 64, false);
    }
  }

  void _drawStem(Canvas canvas, Paint fill, Paint shadow, double w,
      double x, double h, bool hasArms) {
    // Main stem
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.y - h, w, h), const Radius.circular(4)),
      fill,
    );
    // Shadow stripe
    canvas.drawRect(Rect.fromLTWH(x + w - 3, size.y - h + 4, 3, h - 8),
        shadow);

    if (hasArms) {
      // Left arm
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 14, size.y - h * 0.65, 14, 6),
            const Radius.circular(3)),
        fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 14, size.y - h * 0.65 - 20, 6, 22),
            const Radius.circular(3)),
        fill,
      );
      // Right arm
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x + w, size.y - h * 0.55, 14, 6),
            const Radius.circular(3)),
        fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x + w + 8, size.y - h * 0.55 - 18, 6, 20),
            const Radius.circular(3)),
        fill,
      );
    }
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other.parent is DinoComponent) {
      (other.parent as DinoComponent).die();
    }
  }
}
