/// Vertical motion of the dino. A tap launches it; holding the tap
/// softens gravity for up to [maxJumpTime], so the jump goes higher.
class DinoJump {
  static const double gravity = 2500;
  static const double maxJumpTime = 0.19;
  static const double jumpPower = -500;

  double velocityY = 0;
  bool isJumping = false;
  bool isTouching = false;
  double currentJumpTime = 0;

  /// A jump with no hold, as a plain tap starts it.
  void launch() {
    velocityY = jumpPower;
    isJumping = true;
  }

  /// A jump that lasts longer while the finger stays down.
  void press() {
    isTouching = true;
    isJumping = true;
    velocityY = jumpPower;
    currentJumpTime = 0;
  }

  void release() => isTouching = false;

  /// Advances one frame from [y] and returns the new y, landing on [groundY].
  double step(double dt, double y, double groundY) {
    if (isTouching && currentJumpTime < maxJumpTime) {
      velocityY += gravity * dt * 0.15;
      currentJumpTime += dt;
    } else {
      velocityY += gravity * dt;
    }

    final next = y + velocityY * dt;
    if (next < groundY) return next;
    velocityY = 0;
    isJumping = false;
    return groundY;
  }

  void reset() {
    isJumping = false;
    velocityY = 0;
  }
}
