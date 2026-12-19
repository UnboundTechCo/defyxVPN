import 'dart:math';
import 'dart:ui';

import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_components.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_rules.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_sprites.dart';
import 'package:flame/components.dart';

/// The cacti and clouds that scroll past the dino. The game owns the
/// component tree, so parts are mounted through [add] and [remove].
class DinoTrack {
  DinoTrack({required this.sprites, required this.add, required this.remove});

  final DinoSprites sprites;
  final void Function(Component) add;
  final void Function(Component) remove;
  final Random _random = Random();

  final List<SpriteComponent> obstacles = [];
  final List<SpriteComponent> clouds = [];
  double spawnTimer = 0;
  double cloudSpawnTimer = 0;
  double cloudSpawnInterval = DinoRules.firstCloudInterval;

  /// Scrolls everything by one frame; returns true when a cactus hits
  /// [dino], leaving the rest of the frame undone.
  bool move(double dt, double speed, Rect dino) {
    for (final obstacle in obstacles) {
      obstacle.x -= speed * dt;
      if (obstacle.x + obstacle.width < 0) remove(obstacle);
      if (obstacle.toRect().overlaps(dino)) return true;
    }
    obstacles.removeWhere((o) => o.x + o.width < 0);

    for (final cloud in clouds) {
      cloud.x -= (speed * 0.3) * dt;
      if (cloud.x + cloud.width < 0) remove(cloud);
    }
    clouds.removeWhere((c) => c.x + c.width < 0);
    return false;
  }

  /// Adds new cacti and clouds when their timers run out.
  void spawn(double dt, Vector2 game) {
    spawnTimer += dt;
    if (spawnTimer >= DinoRules.spawnInterval) {
      _addAll(obstacles, dinoCactusGroup(sprites, game, _random));
      spawnTimer = 0;
    }

    cloudSpawnTimer += dt;
    if (cloudSpawnTimer >= cloudSpawnInterval) {
      _addAll(clouds, dinoCloudGroup(sprites, game, _random));
      cloudSpawnTimer = 0;
      cloudSpawnInterval = DinoRules.cloudIntervalFor(_random.nextDouble());
    }
  }

  /// Empties the track for a new run.
  void clear() {
    spawnTimer = 0;
    cloudSpawnTimer = 0;
    _removeAll(obstacles);
    _removeAll(clouds);
  }

  void _addAll(List<SpriteComponent> into, List<SpriteComponent> parts) {
    for (final part in parts) {
      into.add(part);
      add(part);
    }
  }

  void _removeAll(List<SpriteComponent> parts) {
    for (final part in parts) {
      remove(part);
    }
    parts.clear();
  }
}
