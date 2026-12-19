import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_components.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_jump.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_rules.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_sprites.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_track.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

/// The offline runner game: tap to start, tap (and hold) to jump.
class DinoGame extends FlameGame with TapCallbacks, HasCollisionDetection {
  final AnimationService _animationService = AnimationService();
  final DinoJump _jump = DinoJump();
  late DinoSprites _sprites;
  late DinoOverlays _overlays;
  late DinoTrack _track;
  late SpriteComponent dino;
  late SpriteComponent ground;
  bool isGameOver = false;
  bool isGameStarted = false;
  double groundOffset = 0;
  double groundSpeed = DinoRules.baseSpeed;

  double animationTimer = 0;
  bool isFirstFrame = true;

  double distanceTraveled = 0;
  int score = 0;
  int highScore = 0;
  double gameTime = 0;
  final List<SpriteComponent> scoreDigits = [];
  final List<SpriteComponent> highScoreDigits = [];

  double get _groundY => size.y - DinoRules.groundGap;

  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _sprites = await DinoSprites.load(images);

    ground = dinoGround(_sprites, size);
    add(ground);
    dino = dinoRunner(_sprites, size);
    add(dino);
    _overlays = DinoOverlays(_sprites, size);
    _track = DinoTrack(sprites: _sprites, add: add, remove: remove);

    if (!isGameStarted && !isGameOver) {
      add(_overlays.startGame);
    }
    updateScoreDisplay();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isGameOver || !isGameStarted) return;

    gameTime += dt;
    distanceTraveled += groundSpeed * dt;
    final newScore = DinoRules.scoreFor(distanceTraveled);
    if (newScore != score) {
      score = newScore;
      updateScoreDisplay();
      groundSpeed = DinoRules.speedFor(score) ?? groundSpeed;
    }

    groundOffset += groundSpeed * dt;
    if (groundOffset >= size.x) groundOffset = 0;
    ground.x = -groundOffset;

    if (!_jump.isJumping && _animationService.shouldAnimate()) {
      animationTimer += dt;
      if (animationTimer >= DinoRules.animationInterval) {
        animationTimer = 0;
        dino.sprite = isFirstFrame ? _sprites.dino1 : _sprites.dino2;
        isFirstFrame = !isFirstFrame;
      }
    }

    if (_jump.isJumping) dino.y = _jump.step(dt, dino.y, _groundY);

    if (_track.move(dt, groundSpeed, dino.toRect())) {
      gameOver();
      return;
    }
    _track.spawn(dt, size);
  }

  void gameOver() {
    isGameOver = true;
    dino.sprite = _sprites.dinoDied;
    if (score > highScore) {
      highScore = score;
      updateHighScoreDisplay();
    }
    add(_overlays.gameOver);
  }

  /// What a completed tap does, after its down and up: the old
  /// TapDetector.onTap, which ran last.
  void _onTap() {
    if (isGameOver) {
      resetGame();
    } else if (!isGameStarted) {
      isGameStarted = true;
      _removeIfMounted(_overlays.startGame);
    } else if (!_jump.isJumping) {
      _jump.launch();
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (isGameOver) {
      resetGame();
      return;
    }
    if (!isGameStarted) {
      _removeIfMounted(_overlays.startGame);
      isGameStarted = true;
      return;
    }
    if (!_jump.isJumping && dino.y >= _groundY) _jump.press();
  }

  @override
  void onTapUp(TapUpEvent event) {
    _jump.release();
    _removeIfMounted(_overlays.startGame);
    _onTap();
  }

  void resetGame() {
    isGameOver = false;
    isGameStarted = false;
    dino.y = _groundY;
    _jump.reset();
    groundOffset = 0;
    ground.x = 0;
    animationTimer = 0;
    isFirstFrame = true;
    dino.sprite = _sprites.dino1;

    distanceTraveled = 0;
    score = 0;
    gameTime = 0;
    groundSpeed = DinoRules.baseSpeed;
    updateScoreDisplay();

    _removeIfMounted(_overlays.gameOver);
    _track.clear();
  }

  void updateScoreDisplay() =>
      _swap(scoreDigits, dinoDigits(_sprites, score, size.x - 70));

  void updateHighScoreDisplay() =>
      _swap(highScoreDigits, dinoHighScore(_sprites, highScore, size));

  void _swap(List<SpriteComponent> shown, List<SpriteComponent> next) {
    for (final part in shown) {
      if (part.isMounted) remove(part);
    }
    shown.clear();
    for (final part in next) {
      shown.add(part);
      add(part);
    }
  }

  void _removeIfMounted(Component component) {
    if (component.isMounted) remove(component);
  }
}
