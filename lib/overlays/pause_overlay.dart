import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/dino_game.dart';

class PauseOverlay extends StatelessWidget {
  final Game game;
  const PauseOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final g = game as DinoGame;
    return Container(
      color: Colors.black.withOpacity(0.6),
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 36),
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
              const Text('⏸', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 8),
              const Text(
                'PAUSED',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF333333),
                  fontFamily: 'monospace',
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Score: ${g.score.toString().padLeft(5, '0')}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: Color(0xFF888888),
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 32),
              _PauseButton(
                label: '▶  RESUME',
                color: const Color(0xFF4CAF50),
                onTap: g.resumeGame,
              ),
              const SizedBox(height: 12),
              _PauseButton(
                label: '⌂  MAIN MENU',
                color: const Color(0xFF607D8B),
                onTap: () {
                  g.overlays.remove('Pause');
                  g.gameState = GameState.menu;
                  g.overlays.add('MainMenu');
                  g.resumeEngine();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PauseButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _PauseButton(
      {required this.label, required this.color, required this.onTap});
  @override
  State<_PauseButton> createState() => _PauseButtonState();
}

class _PauseButtonState extends State<_PauseButton> {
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
