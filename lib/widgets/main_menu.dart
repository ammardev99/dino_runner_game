import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_config/game_config_io.dart';
import '../models/models_io.dart';
import 'widgets_io.dart';

// This represents the main menu overlay.
class MainMenu extends StatelessWidget {
  // An unique identified for this overlay.
  static const id = 'MainMenu';

  // Reference to parent game.
  final DinoRun game;

  const MainMenu(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    const emerald = Color(0xFF22C55E);
    const neonMint = Color(0xFF86EFAC);
    const voidForest = Color(0xFF07120B);

    return ChangeNotifierProvider.value(
      value: game.settings,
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
                    foregroundPainter: const _MainMenuCornerPainter(
                      color: emerald,
                    ),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                      decoration: BoxDecoration(
                        color: voidForest.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: emerald.withValues(alpha: 0.55),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: emerald.withValues(alpha: 0.16),
                            blurRadius: 28,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Interactive sprite preview
                          const _GifTapPlayer(
                            assetPath: 'assets/images/DinoSprites_tard.gif',
                            size: 74,
                            accentColor: neonMint,
                          ),

                          const SizedBox(height: 14),

                          // Header bar with slanted badge
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Transform(
                                transform: Matrix4.skewX(-0.18),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  color: neonMint,
                                  child: Transform(
                                    transform: Matrix4.skewX(0.18),
                                    child: const Text(
                                      'GAME',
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
                              const Flexible(
                                child: Text(
                                  'DINO RUN',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.4,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Selector<Settings, bool>(
                                selector: (_, settings) => settings.bgm,
                                // ignore: unnecessary_underscores
                                builder: (context, bgm, __) {
                                  return IconButton(
                                    tooltip: bgm ? 'Mute music' : 'Play music',
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      bgm
                                          ? Icons.music_note_rounded
                                          : Icons.music_off_rounded,
                                      size: 20,
                                      color: bgm
                                          ? neonMint
                                          : Colors.white.withValues(
                                              alpha: 0.55,
                                            ),
                                    ),
                                    onPressed: () {
                                      final nextValue = !bgm;
                                      Provider.of<Settings>(
                                        context,
                                        listen: false,
                                      ).bgm = nextValue;
                                      if (nextValue) {
                                        AudioManager.instance.startBgm(
                                          '8BitPlatformerLoop.wav',
                                        );
                                      } else {
                                        AudioManager.instance.stopBgm();
                                      }
                                    },
                                  );
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Primary CTA
                          SizedBox(
                            width: double.infinity,
                            child: _MainMenuArcadeButton(
                              label: 'PLAY',
                              icon: Icons.play_arrow_rounded,
                              fillColor: emerald,
                              shadowColor: const Color(0xFF14532D),
                              textColor: voidForest,
                              onTap: () {
                                game.startGamePlay();
                                game.overlays.remove(MainMenu.id);
                                game.overlays.add(Hud.id);
                              },
                            ),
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

class _MainMenuArcadeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color fillColor;
  final Color shadowColor;
  final Color textColor;
  final Color? borderColor;
  final VoidCallback onTap;

  const _MainMenuArcadeButton({
    required this.label,
    required this.icon,
    required this.fillColor,
    required this.shadowColor,
    required this.textColor,
    required this.onTap,
    // ignore: unused_element_parameter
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
          height: 50,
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
              Icon(icon, size: 22, color: textColor),
              const SizedBox(width: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MainMenuCornerPainter extends CustomPainter {
  final Color color;

  const _MainMenuCornerPainter({required this.color});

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
  bool shouldRepaint(covariant _MainMenuCornerPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _GifTapPlayer extends StatefulWidget {
  final String assetPath;
  final double size;
  final Color accentColor;

  const _GifTapPlayer({
    required this.assetPath,
    this.size = 56,
    this.accentColor = const Color(0xFF86EFAC),
  });

  @override
  State<_GifTapPlayer> createState() => _GifTapPlayerState();
}

class _GifTapPlayerState extends State<_GifTapPlayer> {
  bool _isPlaying = false;
  Key _gifKey = UniqueKey();

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _gifKey = UniqueKey();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlay,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: widget.size,
            height: widget.size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: _isPlaying
                      ? Image.asset(
                          widget.assetPath,
                          key: _gifKey,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        )
                      : Image.asset(
                          widget.assetPath,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                          // ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// import 'dart:ui';

// import 'package:flutter/material.dart';

// import '../game_config/dino_run.dart';
// import 'widgets_io.dart';

// // This represents the main menu overlay.
// class MainMenu extends StatelessWidget {
//   // An unique identified for this overlay.
//   static const id = 'MainMenu';

//   // Reference to parent game.
//   final DinoRun game;

//   const MainMenu(this.game, {super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//         child: Card(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           color: Colors.black.withAlpha(100),
//           child: FittedBox(
//             fit: BoxFit.scaleDown,
//             child: Padding(
//               padding: const EdgeInsets.symmetric(
//                 vertical: 20,
//                 horizontal: 100,
//               ),
//               child: Wrap(
//                 direction: Axis.vertical,
//                 crossAxisAlignment: WrapCrossAlignment.center,
//                 spacing: 10,
//                 children: [
//                   const Text(
//                     'Start Game',
//                     style: TextStyle(fontSize: 50, color: Colors.white),
//                   ),
//                   ElevatedButton(
//                     onPressed: () {
//                       game.startGamePlay();
//                       game.overlays.remove(MainMenu.id);
//                       game.overlays.add(Hud.id);
//                     },
//                     child: const Text('Play', style: TextStyle(fontSize: 30)),
//                   ),
//                   // ElevatedButton(
//                   //   onPressed: () {
//                   //     game.overlays.remove(MainMenu.id);
//                   //     game.overlays.add(SettingsMenu.id);
//                   //   },
//                   //   child: const Text(
//                   //     'Settings',
//                   //     style: TextStyle(fontSize: 30),
//                   //   ),
//                   // ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
