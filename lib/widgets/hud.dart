// ignore_for_file: deprecated_member_use, unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_config/dino_run.dart';
import '../game_config/audio_manager.dart';
import '/models/player_data.dart';
import 'widgets_io.dart';

class Hud extends StatelessWidget {
  static const id = 'Hud';
  final DinoRun game;

  const Hud(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ChangeNotifierProvider.value(
      value: game.playerData,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Score & High Score pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.65),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Selector<PlayerData, int>(
                      selector: (_, playerData) => playerData.currentScore,
                      builder: (_, score, __) {
                        return Text(
                          'SCORE $score',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.8,
                          ),
                        );
                      },
                    ),
                    Selector<PlayerData, int>(
                      selector: (_, playerData) => playerData.highScore,
                      builder: (_, highScore, __) {
                        return Text(
                          'BEST $highScore',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.greenAccent.shade100,
                            letterSpacing: 0.6,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Lives pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: Selector<PlayerData, int>(
                  selector: (_, playerData) => playerData.lives,
                  builder: (_, lives, __) {
                    return 
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        final filled = index < lives;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1.5),
                          child: Icon(
                            filled ? Icons.favorite : Icons.favorite_border,
                            size: 18,
                            color: filled
                                ? Colors.redAccent
                                : Colors.white.withValues(alpha: 0.45),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),

              // Ergonomic pause button
              Container(
                margin: const EdgeInsets.only(right: 20),
                child: IconButton(
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all(
                      Colors.black.withValues(alpha: 0.45),
                    ),
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: scheme.primary.withValues(alpha: 0.65),
                          width: 1.2,
                        ),
                      ),
                    ),
                  ),
                  onPressed: () {
                    game.overlays.remove(Hud.id);
                    game.overlays.add(PauseMenu.id);
                    game.pauseEngine();
                    AudioManager.instance.pauseBgm();
                  },
                  icon: const Icon(Icons.pause, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
