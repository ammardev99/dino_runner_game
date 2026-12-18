import 'dart:math';
import 'dart:ui';

import 'package:flame/game.dart' hide Matrix4;
import 'package:flutter/material.dart';

import '../game_config/game_config_io.dart';
import 'widgets_io.dart';


class PreloadMenu extends StatefulWidget {
  static const id = 'PreloadMenu';

  final DinoRun game;
  final int minSeconds;
  final int maxSeconds;

  const PreloadMenu(
    this.game, {
    super.key,
    this.minSeconds = 2,
    this.maxSeconds = 5,
  });

  @override
  State<PreloadMenu> createState() => _PreloadMenuState();
}

class _PreloadMenuState extends State<PreloadMenu> {
  late final int _durationSeconds;
  late final PreloadScene _scene;
  bool _finished = false;

  @override
  void initState() {
    super.initState();

    final span = max(0, widget.maxSeconds - widget.minSeconds);
    _durationSeconds = widget.minSeconds + Random().nextInt(span + 1);

    _scene = PreloadScene(
      durationSeconds: _durationSeconds.toDouble(),
      onComplete: _finishLoading,
    );
  }

  void _finishLoading() {
    if (_finished || !mounted) return;
    _finished = true;

    // Match this filename/method to your jump sound in AudioManager.
    AudioManager.instance.playSfx('jump14.wav');

    widget.game.overlays.remove(PreloadMenu.id);
    widget.game.overlays.add(MainMenu.id);
  }

  @override
  Widget build(BuildContext context) {
    const emerald = Color(0xFF22C55E);
    const neonMint = Color(0xFF86EFAC);
    const voidForest = Color(0xFF07120B);

    return Stack(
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
                  voidForest.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0.88),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                  decoration: BoxDecoration(
                    color: voidForest.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: emerald.withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: emerald.withValues(alpha: 0.18),
                        blurRadius: 28,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: ValueListenableBuilder<double>(
                    valueListenable: _scene.progress,
                    builder: (context, progress, _) {
                      final pct = (progress * 100).round().clamp(0, 100);

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 76,
                            width: double.infinity,
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                const dinoSize = 42.0;
                                final trackWidth = max(
                                  1.0,
                                  constraints.maxWidth - 24,
                                );
                                final tipX = 12 + trackWidth * progress;
                                final hop = sin(progress * pi * 6).abs() * 5.0;
                                final dinoLeft = (tipX - dinoSize * 0.75).clamp(
                                  0.0,
                                  max(0.0, constraints.maxWidth - dinoSize),
                                );

                                return Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Positioned.fill(
                                      child: GameWidget(game: _scene),
                                    ),
                                    ValueListenableBuilder<bool>(
                                      valueListenable: _scene.hasSpriteSheet,
                                      builder: (context, hasSheet, _) {
                                        if (hasSheet) {
                                          return const SizedBox.shrink();
                                        }
                                        return Positioned(
                                          left: dinoLeft.toDouble(),
                                          bottom: 14 + hop,
                                          child: SizedBox(
                                            width: dinoSize,
                                            height: dinoSize,
                                            child: Image.asset(
                                              'assets/images/DinoSprites_tard.gif',
                                              fit: BoxFit.contain,
                                              gaplessPlayback: true,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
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
                              const Expanded(
                                child: Text(
                                  'Loading...',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.4,
                                    color: neonMint,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$pct%',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
