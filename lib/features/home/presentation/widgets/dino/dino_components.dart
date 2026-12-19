import 'dart:math';

import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_rules.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_sprites.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

SpriteComponent _sprite(Sprite sprite, Vector2 size, Vector2 position) =>
    SpriteComponent()
      ..sprite = sprite
      ..size = size
      ..position = position;

SpriteComponent _centered(Sprite sprite, Vector2 size, Vector2 position) =>
    _sprite(sprite, size, position)..anchor = Anchor.center;

/// The banners laid over the game: start, game over and restart.
class DinoOverlays {
  DinoOverlays(DinoSprites sprites, Vector2 game)
    : gameOver = _centered(
        sprites.gameOver,
        Vector2(175, 81),
        Vector2(game.x / 2, game.y / 2),
      ),
      restart = _centered(
        sprites.restart,
        Vector2(36, 32),
        Vector2(game.x / 2 - 18, game.y / 2),
      ),
      startGame = _centered(
        sprites.startGame,
        Vector2(241, 20),
        Vector2(game.x / 2, game.y / 2),
      );

  final SpriteComponent gameOver;
  final SpriteComponent restart;
  final SpriteComponent startGame;
}

SpriteComponent dinoGround(DinoSprites sprites, Vector2 game) =>
    _sprite(sprites.ground, Vector2(game.x * 2, 25), Vector2(0, game.y - 12));

SpriteComponent dinoRunner(DinoSprites sprites, Vector2 game) =>
    _sprite(sprites.dino1, Vector2(40, 40), Vector2(50, game.y - 40));

/// The digits of [value], left edge at [left].
List<SpriteComponent> dinoDigits(DinoSprites sprites, int value, double left) {
  final digits = DinoRules.digitsOf(value);
  return [
    for (int i = 0; i < digits.length; i++)
      _sprite(
        sprites.numbers[digits[i]],
        Vector2(9, 11),
        Vector2(left + (i * 12), 20),
      ),
  ];
}

/// The "HI" label and its digits, right of the score.
List<SpriteComponent> dinoHighScore(
  DinoSprites sprites,
  int value,
  Vector2 game,
) => [
  _sprite(sprites.highScoreText, Vector2(19, 11), Vector2(game.x - 195, 20)),
  ...dinoDigits(sprites, value, game.x - 165),
];

/// A group of one to three cacti entering at the right edge.
List<SpriteComponent> dinoCactusGroup(
  DinoSprites sprites,
  Vector2 game,
  Random random,
) {
  final isSmall = random.nextBool();
  final sprite = isSmall ? sprites.cactusSmall : sprites.cactusLarge;
  final groupSize = isSmall ? random.nextInt(3) + 1 : random.nextInt(2) + 1;
  final width = isSmall ? 16.0 : 22.0;
  final height = isSmall ? 30.0 : 42.0;
  final spacing = isSmall ? 20.0 : 22.0;
  final baseX = game.x + 10;

  final cacti = <SpriteComponent>[];
  for (int i = 0; i < groupSize; i++) {
    final finalHeight = height * (0.9 + (random.nextDouble() * 0.2));
    cacti.add(
      _sprite(
        sprite,
        Vector2(width, finalHeight),
        Vector2(baseX + i * spacing, game.y - finalHeight),
      ),
    );
  }
  return cacti;
}

/// A group of one to four faded clouds entering at the right edge.
List<SpriteComponent> dinoCloudGroup(
  DinoSprites sprites,
  Vector2 game,
  Random random,
) {
  final count = DinoRules.cloudCountFor(random.nextDouble());
  final clouds = <SpriteComponent>[];
  for (int i = 0; i < count; i++) {
    const minY = 20.0;
    final maxY = game.y * 0.4;
    final cloudY = minY + random.nextDouble() * (maxY - minY);
    final scale = 0.5 + random.nextDouble() * 0.3;
    final xOffset = i * (100 + random.nextDouble() * 200);

    clouds.add(
      _sprite(
        sprites.cloud,
        Vector2(94 * scale, 34 * scale),
        Vector2(game.x + 50 + xOffset, cloudY),
      )..paint = (Paint()..color = const Color.fromRGBO(255, 255, 255, 0.7)),
    );
  }
  return clouds;
}
