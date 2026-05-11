import 'dart:math';
import 'package:flame/components.dart';
import '../components/bird_component.dart';
import '../components/cactus_component.dart';
import '../components/cloud_component.dart';
import '../dino_game.dart';
import '../utils/constants.dart';


class ObstacleManager extends Component with HasGameRef<DinoGame> {
  final Random _rng = Random();
  double _obstacleTimer = 0;
  double _cloudTimer = 0;
  double _nextObstacleIn = 1.8;
  double _nextCloudIn = 1.0;

  @override
  void update(double dt) {
    super.update(dt);
    if (gameRef.isPlaying) {
      _obstacleTimer += dt;
      _cloudTimer += dt;
      if (_obstacleTimer >= _nextObstacleIn) {
        _spawnObstacle();
        _obstacleTimer = 0;
        _nextObstacleIn = _randomInterval();
      }
      if (_cloudTimer >= _nextCloudIn) {
        _spawnCloud();
        _cloudTimer = 0;
        _nextCloudIn = 1.5 + _rng.nextDouble() * 3.0;
      }
    }
  }

  void _spawnObstacle() {
    final sw = gameRef.size.x;
    final groundY = gameRef.groundY;
    final roll = _rng.nextInt(10);
    if (roll < 7) {
      // 70% cactus
      final variant = _rng.nextInt(3);
      gameRef.add(CactusComponent(
        position: Vector2(sw + 50, groundY),
        variant: variant,
      ));
    } else {
      // 30% bird – random height
      final heights = BirdHeight.values;
      final bh = heights[_rng.nextInt(heights.length)];
      final yOffset = _birdY(bh, groundY);
      gameRef.add(BirdComponent(
        position: Vector2(sw + 50, yOffset),
        birdHeight: bh,
      ));
    }
  }

  double _birdY(BirdHeight bh, double groundY) {
    switch (bh) {
      case BirdHeight.low:
        return groundY - 10; // just above ground
      case BirdHeight.mid:
        return groundY - 60; // mid air
      case BirdHeight.high:
        return groundY - 110; // high – must duck
    }
  }

  void _spawnCloud() {
    final sw = gameRef.size.x;
    final sh = gameRef.size.y;
    final y = 20.0 + _rng.nextDouble() * (sh * GameConfig.groundFraction * 0.4);
    gameRef.add(CloudComponent(position: Vector2(sw + 20, y)));
  }

  double _randomInterval() {
    // Shorter intervals as speed increases
    final factor = 1.0 -
        ((gameRef.gameSpeed - GameConfig.initialSpeed) /
                (GameConfig.maxSpeed - GameConfig.initialSpeed))
            .clamp(0.0, 0.6);
    final min = GameConfig.minSpawnInterval * factor;
    final max = GameConfig.maxSpawnInterval * factor;
    return min + _rng.nextDouble() * (max - min);
  }

  void reset() {
    _obstacleTimer = 0;
    _cloudTimer = 0;
    _nextObstacleIn = 1.8;
    _nextCloudIn = 1.0;
    // Remove existing obstacles/clouds
    gameRef.children
        .whereType<CactusComponent>()
        .toList()
        .forEach((c) => c.removeFromParent());
    gameRef.children
        .whereType<BirdComponent>()
        .toList()
        .forEach((b) => b.removeFromParent());
    gameRef.children
        .whereType<CloudComponent>()
        .toList()
        .forEach((c) => c.removeFromParent());
  }
}
