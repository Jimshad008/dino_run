import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import '../dino_game.dart';
import '../utils/constants.dart';

enum DinoState { running, jumping, ducking, dead }

class DinoComponent extends SpriteAnimationComponent
    with HasGameRef<DinoGame>, CollisionCallbacks {
  DinoState dinoState = DinoState.running;
  double velocityY = 0;
  bool isOnGround = true;
  bool isDucking = false;

  late SpriteAnimation _runAnim;
  late SpriteAnimation _jumpAnim;
  late SpriteAnimation _duckAnim;
  late SpriteAnimation _deadAnim;
  late RectangleHitbox _hitbox;

  DinoComponent()
      : super(
          size: Vector2(GameConfig.dinoWidth, GameConfig.dinoHeight),
          anchor: Anchor.bottomLeft,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final sheet = SpriteSheet.fromColumnsAndRows(
      image: await gameRef.images.load('spritesheet.png'),
      columns: 30,
      rows: 1,
    );
    _runAnim  = sheet.createAnimation(row: 0, stepTime: 0.08, from: 10, to: 18);
    _jumpAnim = sheet.createAnimation(row: 0, stepTime: 0.12, from: 0,  to: 4);
    _duckAnim = sheet.createAnimation(row: 0, stepTime: 0.10, from: 5,  to: 9);
    _deadAnim = sheet.createAnimation(row: 0, stepTime: 0.15, from: 29, to: 30);
    animation = _runAnim;

    _hitbox = RectangleHitbox(
      size: Vector2(size.x * 0.55, size.y * 0.75),
      position: Vector2(size.x * 0.22, size.y * 0.12),
    );
    add(_hitbox);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (dinoState == DinoState.dead) return;

    if (!isOnGround) {
      velocityY += GameConfig.gravity * dt;
      position.y += velocityY * dt;
      final groundY = gameRef.groundY;
      if (position.y >= groundY) {
        position.y = groundY;
        velocityY = 0;
        isOnGround = true;
        _setState(isDucking ? DinoState.ducking : DinoState.running);
      }
    }
  }

  void jump() {
    if (!isOnGround || dinoState == DinoState.dead) return;
    velocityY = GameConfig.jumpVelocity;
    isOnGround = false;
    _setState(DinoState.jumping);
  }

  void startDuck() {
    isDucking = true;
    if (isOnGround && dinoState != DinoState.dead) {
      _setState(DinoState.ducking);
    }
  }

  void stopDuck() {
    isDucking = false;
    if (isOnGround && dinoState != DinoState.dead) {
      _setState(DinoState.running);
    }
  }

  void die() {
    if (dinoState == DinoState.dead) return;
    _setState(DinoState.dead);
    gameRef.onDinoHit();
  }

  void reset() {
    dinoState = DinoState.running;
    velocityY = 0;
    isOnGround = true;
    isDucking = false;
    size = Vector2(GameConfig.dinoWidth, GameConfig.dinoHeight);
    animation = _runAnim;
    _hitbox.size = Vector2(size.x * 0.55, size.y * 0.75);
    _hitbox.position = Vector2(size.x * 0.22, size.y * 0.12);
  }

  void _setState(DinoState newState) {
    if (dinoState == newState) return;
    dinoState = newState;
    switch (dinoState) {
      case DinoState.running:
        size.y = GameConfig.dinoHeight;
        animation = _runAnim;
        _hitbox.size = Vector2(size.x * 0.55, size.y * 0.75);
        _hitbox.position = Vector2(size.x * 0.22, size.y * 0.12);
      case DinoState.jumping:
        size.y = GameConfig.dinoHeight;
        animation = _jumpAnim;
      case DinoState.ducking:
        size.y = GameConfig.dinoDuckHeight;
        animation = _duckAnim;
        _hitbox.size = Vector2(size.x * 0.70, size.y * 0.65);
        _hitbox.position = Vector2(size.x * 0.10, size.y * 0.20);
      case DinoState.dead:
        animation = _deadAnim;
    }
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other.parent is! DinoComponent) {
      die();
    }
  }
}
