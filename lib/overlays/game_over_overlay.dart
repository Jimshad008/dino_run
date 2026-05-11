import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/dino_game.dart';
import '../game/utils/high_score.dart';

class GameOverOverlay extends StatefulWidget {
  final Game game;
  const GameOverOverlay({super.key, required this.game});
  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game as DinoGame;
    final isNewHigh = g.score >= HighScoreManager.highScore;

    return Container(
      color: Colors.black.withOpacity(0.55),
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnim,
          child: Container(
            width: 340,
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 40),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F3EC),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('💀', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                const Text(
                  'GAME OVER',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF333333),
                    fontFamily: 'monospace',
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 24),
                // Score row
                _ScoreRow(
                  label: 'SCORE',
                  value: g.score.toString().padLeft(5, '0'),
                  highlight: false,
                ),
                const SizedBox(height: 8),
                _ScoreRow(
                  label: 'BEST',
                  value: HighScoreManager.highScore.toString().padLeft(5, '0'),
                  highlight: isNewHigh,
                ),
                if (isNewHigh) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFFD700)),
                    ),
                    child: const Text(
                      '🏆 NEW HIGH SCORE!',
                      style: TextStyle(
                        color: Color(0xFFB8860B),
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                // Restart button
                _ActionButton(
                  label: '↺  PLAY AGAIN',
                  color: const Color(0xFF4CAF50),
                  onTap: g.startGame,
                ),
                const SizedBox(height: 12),
                // Main menu button
                _ActionButton(
                  label: '⌂  MAIN MENU',
                  color: const Color(0xFF607D8B),
                  onTap: () {
                    g.gameState = GameState.menu;
                    g.overlays.remove('GameOver');
                    g.overlays.add('MainMenu');
                    g.resumeEngine();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _ScoreRow(
      {required this.label, required this.value, required this.highlight});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                fontFamily: 'monospace',
                color: Color(0xFF888888),
                fontSize: 15,
                letterSpacing: 2)),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: highlight ? const Color(0xFFB8860B) : const Color(0xFF333333),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton(
      {required this.label, required this.color, required this.onTap});
  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _hovered ? widget.color.withOpacity(0.85) : widget.color,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(_hovered ? 0.5 : 0.3),
                blurRadius: _hovered ? 16 : 6,
                offset: const Offset(0, 3),
              )
            ],
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }
}
