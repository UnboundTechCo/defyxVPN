import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_game.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The dino game shown under the header while offline. The screen owns
/// [game], so it keeps its state while it is hidden.
class DinoGameBox extends StatelessWidget {
  const DinoGameBox({super.key, required this.game});

  final DinoGame game;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200.h,
      // The game is touch-only. Flame's GameWidget would otherwise grab
      // focus and swallow every key (D-pad and Back included).
      child: ExcludeFocus(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: GameWidget(game: game, autofocus: false),
        ),
      ),
    );
  }
}
