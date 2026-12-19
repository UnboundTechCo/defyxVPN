import 'dart:ui' as ui;

import 'package:flame/cache.dart';
import 'package:flame/components.dart';

/// Every sprite of the dino game, cut from one sheet.
class DinoSprites {
  DinoSprites._(ui.Image sheet)
    : dino1 = _cut(sheet, 176, 54, 89, 97),
      dino2 = _cut(sheet, 296, 54, 89, 97),
      dinoDied = _cut(sheet, 404, 79, 115, 75),
      ground = _cut(sheet, 56, 229, 1300, 65),
      cactusSmall = _cut(sheet, 586, 88, 56, 64),
      cactusLarge = _cut(sheet, 706, 54, 56, 98),
      cloud = _cut(sheet, 1091, 87, 94, 34),
      highScoreText = _cut(sheet, 156, 11, 19, 11),
      gameOver = _cut(sheet, 844, 77, 175, 81),
      startGame = _cut(sheet, 841, 43, 241, 20),
      restart = _cut(sheet, 2, 2, 36, 32),
      numbers = [
        for (int i = 0; i < 10; i++) _cut(sheet, 56 + (i * 10), 11, 9, 11),
      ];

  static Future<DinoSprites> load(Images images) async =>
      DinoSprites._(await images.load('game_assets.png'));

  final Sprite dino1;
  final Sprite dino2;
  final Sprite dinoDied;
  final Sprite ground;
  final Sprite cactusSmall;
  final Sprite cactusLarge;
  final Sprite cloud;
  final Sprite highScoreText;
  final Sprite gameOver;
  final Sprite startGame;
  final Sprite restart;

  /// Digits 0 to 9, in order.
  final List<Sprite> numbers;

  static Sprite _cut(ui.Image sheet, double x, double y, double w, double h) =>
      Sprite(sheet, srcPosition: Vector2(x, y), srcSize: Vector2(w, h));
}
