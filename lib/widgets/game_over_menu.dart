// ignore_for_file: unnecessary_underscores

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '/models/player_data.dart';
import '../game_config/audio_manager.dart';
import '../game_config/dino_run.dart';
import 'widgets_io.dart';

class GameOverMenu extends StatelessWidget {
  static const id = 'GameOverMenu';
  final DinoRun game;

  const GameOverMenu(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    const emerald = Color(0xFF22C55E);
    const neonMint = Color(0xFF86EFAC);
    const voidForest = Color(0xFF07120B);

    return ChangeNotifierProvider.value(
      value: game.playerData,
      child: Stack(
        fit: StackFit.expand,
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.1,
                  colors: [
                    voidForest.withValues(alpha: 0.45),
                    Colors.black.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Selector<PlayerData, (int current, int high)>(
                    selector: (_, p) => (p.currentScore, p.highScore),
                    builder: (_, scores, __) {
                      final (current, high) = scores;
                      final isNewBest = current > 0 && current >= high;
                      final accent = isNewBest ? neonMint : emerald;

                      return CustomPaint(
                        foregroundPainter: _ArcadeCornerPainter(color: accent),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                          decoration: BoxDecoration(
                            color: voidForest.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.55),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: emerald.withValues(
                                  alpha: isNewBest ? 0.28 : 0.12,
                                ),
                                blurRadius: 28,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Header bar with slanted badge
                              Row(
                                children: [
                                  Transform(
                                    transform: Matrix4.skewX(-0.18),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      color: isNewBest
                                          ? neonMint
                                          : Colors.redAccent.withValues(
                                              alpha: 0.85,
                                            ),
                                      child: Transform(
                                        transform: Matrix4.skewX(0.18),
                                        child: Text(
                                          isNewBest ? 'NEW RECORD' : 'KO',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.2,
                                            color: isNewBest
                                                ? voidForest
                                                : Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Text(
                                      'GAME OVER',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.4,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // Split telemetry strip (no stacked bloat)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: accent.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: IntrinsicHeight(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'RUN SCORE',
                                              style: TextStyle(
                                                fontSize: 10,
                                                letterSpacing: 1.3,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white.withValues(
                                                  alpha: 0.6,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '$current',
                                              style: TextStyle(
                                                fontSize: 34,
                                                fontWeight: FontWeight.w900,
                                                height: 1.05,
                                                color: accent,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      VerticalDivider(
                                        width: 20,
                                        thickness: 1,
                                        color: Colors.white.withValues(
                                          alpha: 0.14,
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.bolt_rounded,
                                                  size: 13,
                                                  color: isNewBest
                                                      ? neonMint
                                                      : Colors.amber.shade300,
                                                ),
                                                const SizedBox(width: 2),
                                                Text(
                                                  isNewBest ? 'TOP 1' : 'BEST',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    letterSpacing: 1.3,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white
                                                        .withValues(alpha: 0.6),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '$high',
                                              style: const TextStyle(
                                                fontSize: 34,
                                                fontWeight: FontWeight.w900,
                                                height: 1.05,
                                                color: Colors.white,
                                                fontFeatures: [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Tactile arcade actions
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: _ArcadeButton(
                                      label: 'MENU',
                                      icon: Icons.grid_view_rounded,
                                      fillColor: const Color(0xFF14261B),
                                      shadowColor: Colors.black,
                                      textColor: Colors.white,
                                      borderColor: Colors.white.withValues(
                                        alpha: 0.2,
                                      ),
                                      onTap: () {
                                        game.overlays.remove(GameOverMenu.id);
                                        game.overlays.add(MainMenu.id);
                                        game.resumeEngine();
                                        game.reset();
                                        AudioManager.instance.resumeBgm();
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    flex: 3,
                                    child: _ArcadeButton(
                                      label: 'PLAY AGAIN',
                                      icon: Icons.replay_rounded,
                                      fillColor: emerald,
                                      shadowColor: const Color(0xFF14532D),
                                      textColor: voidForest,
                                      onTap: () {
                                        game.overlays.remove(GameOverMenu.id);
                                        game.overlays.add(Hud.id);
                                        game.resumeEngine();
                                        game.reset();
                                        game.startGamePlay();
                                        AudioManager.instance.resumeBgm();
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcadeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color fillColor;
  final Color shadowColor;
  final Color textColor;
  final Color? borderColor;
  final VoidCallback onTap;

  const _ArcadeButton({
    required this.label,
    required this.icon,
    required this.fillColor,
    required this.shadowColor,
    required this.textColor,
    required this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor ?? Colors.transparent),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: textColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArcadeCornerPainter extends CustomPainter {
  final Color color;

  const _ArcadeCornerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 14.0;
    const r = 18.0;

    // Top-left bracket
    canvas.drawLine(Offset(0, r), Offset(0, len + r * 0.3), paint);
    canvas.drawLine(Offset(r, 0), Offset(len + r * 0.3, 0), paint);

    // Bottom-right bracket
    canvas.drawLine(
      Offset(size.width, size.height - r),
      Offset(size.width, size.height - len - r * 0.3),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - r, size.height),
      Offset(size.width - len - r * 0.3, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ArcadeCornerPainter oldDelegate) =>
      oldDelegate.color != color;
}

// import 'dart:ui';

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '/models/player_data.dart';
// import '../game_config/audio_manager.dart';
// import '../game_config/dino_run.dart';
// import 'widgets_io.dart';

// // This represents the game over overlay,
// // displayed with dino runs out of lives.
// class GameOverMenu extends StatelessWidget {
//   // An unique identified for this overlay.
//   static const id = 'GameOverMenu';

//   // Reference to parent game.
//   final DinoRun game;

//   const GameOverMenu(this.game, {super.key});

//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider.value(
//       value: game.playerData,
//       child: Center(
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//           child: Card(
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(20),
//             ),
//             color: Colors.black.withAlpha(100),
//             child: FittedBox(
//               fit: BoxFit.scaleDown,
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 20,
//                   horizontal: 100,
//                 ),
//                 child: Wrap(
//                   direction: Axis.vertical,
//                   crossAxisAlignment: WrapCrossAlignment.center,
//                   spacing: 10,
//                   children: [
//                     const Text(
//                       'Game Over',
//                       style: TextStyle(fontSize: 40, color: Colors.white),
//                     ),
//                     Selector<PlayerData, int>(
//                       selector: (_, playerData) => playerData.currentScore,
//                       // ignore: unnecessary_underscores
//                       builder: (_, score, __) {
//                         return Text(
//                           'You Score: $score',
//                           style: const TextStyle(
//                             fontSize: 40,
//                             color: Colors.white,
//                           ),
//                         );
//                       },
//                     ),
//                     ElevatedButton(
//                       child: const Text(
//                         'Restart',
//                         style: TextStyle(fontSize: 30),
//                       ),
//                       onPressed: () {
//                         game.overlays.remove(GameOverMenu.id);
//                         game.overlays.add(Hud.id);
//                         game.resumeEngine();
//                         game.reset();
//                         game.startGamePlay();
//                         AudioManager.instance.resumeBgm();
//                       },
//                     ),
//                     ElevatedButton(
//                       child: const Text('Exit', style: TextStyle(fontSize: 30)),
//                       onPressed: () {
//                         game.overlays.remove(GameOverMenu.id);
//                         game.overlays.add(MainMenu.id);
//                         game.resumeEngine();
//                         game.reset();
//                         AudioManager.instance.resumeBgm();
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
