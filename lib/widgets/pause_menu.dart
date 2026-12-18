// ignore_for_file: unnecessary_underscores

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '/models/player_data.dart';
import '../game_config/audio_manager.dart';
import '../game_config/dino_run.dart';
import 'widgets_io.dart';

class PauseMenu extends StatelessWidget {
  static const id = 'PauseMenu';
  final DinoRun game;

  const PauseMenu(this.game, {super.key});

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
                  child: CustomPaint(
                    foregroundPainter: const _ArcadeCornerPainter(
                      color: emerald,
                    ),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                      decoration: BoxDecoration(
                        color: voidForest.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: emerald.withValues(alpha: 0.55),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: emerald.withValues(alpha: 0.14),
                            blurRadius: 26,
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
                                  color: emerald,
                                  child: Transform(
                                    transform: Matrix4.skewX(0.18),
                                    child: const Text(
                                      'HOLD',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.2,
                                        color: voidForest,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'PAUSED',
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

                          // Current score readout
                          Selector<PlayerData, int>(
                            selector: (_, playerData) =>
                                playerData.currentScore,
                            builder: (_, score, __) {
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: emerald.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'CURRENT SCORE',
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
                                      '$score',
                                      style: const TextStyle(
                                        fontSize: 34,
                                        fontWeight: FontWeight.w900,
                                        height: 1.05,
                                        color: neonMint,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 14),

                          // Actions: Resume & Exit (Restart commented out)
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: _ArcadeButton(
                                  label: 'EXIT',
                                  icon: Icons.logout_rounded,
                                  fillColor: const Color(0xFF14261B),
                                  shadowColor: Colors.black,
                                  textColor: Colors.white,
                                  borderColor: Colors.white.withValues(
                                    alpha: 0.2,
                                  ),
                                  onTap: () {
                                    game.overlays.remove(PauseMenu.id);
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
                                  label: 'RESUME',
                                  icon: Icons.play_arrow_rounded,
                                  fillColor: emerald,
                                  shadowColor: const Color(0xFF14532D),
                                  textColor: voidForest,
                                  onTap: () {
                                    game.overlays.remove(PauseMenu.id);
                                    game.overlays.add(Hud.id);
                                    game.resumeEngine();
                                    AudioManager.instance.resumeBgm();
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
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

// // This represents the pause menu overlay.
// class PauseMenu extends StatelessWidget {
//   // An unique identified for this overlay.
//   static const id = 'PauseMenu';

//   // Reference to parent game.
//   final DinoRun game;

//   const PauseMenu(this.game, {super.key});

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
//                     Padding(
//                       padding: const EdgeInsets.all(10),
//                       child: Selector<PlayerData, int>(
//                         selector: (_, playerData) => playerData.currentScore,
//                         // ignore: unnecessary_underscores
//                         builder: (_, score, __) {
//                           return Text(
//                             'Score: $score',
//                             style: const TextStyle(
//                               fontSize: 40,
//                               color: Colors.white,
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                     ElevatedButton(
//                       onPressed: () {
//                         game.overlays.remove(PauseMenu.id);
//                         game.overlays.add(Hud.id);
//                         game.resumeEngine();
//                         AudioManager.instance.resumeBgm();
//                       },
//                       child: const Text(
//                         'Resume',
//                         style: TextStyle(fontSize: 30),
//                       ),
//                     ),
//                     ElevatedButton(
//                       onPressed: () {
//                         game.overlays.remove(PauseMenu.id);
//                         game.overlays.add(Hud.id);
//                         game.resumeEngine();
//                         game.reset();
//                         game.startGamePlay();
//                         AudioManager.instance.resumeBgm();
//                       },
//                       child: const Text(
//                         'Restart',
//                         style: TextStyle(fontSize: 30),
//                       ),
//                     ),
//                     ElevatedButton(
//                       onPressed: () {
//                         game.overlays.remove(PauseMenu.id);
//                         game.overlays.add(MainMenu.id);
//                         game.resumeEngine();
//                         game.reset();
//                         AudioManager.instance.resumeBgm();
//                       },
//                       child: const Text('Exit', style: TextStyle(fontSize: 30)),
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
