import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/dino_game.dart';

class MainMenuOverlay extends StatelessWidget {
  final Game game;
  const MainMenuOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final g = game as DinoGame;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7F3EC), Color(0xFFEDE8DC)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            const Text(
              '🦕 DINO RUN',
              style: TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.w900,
                color: Color(0xFF333333),
                letterSpacing: 4,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'AN ENDLESS RUNNER',
              style: TextStyle(
                fontSize: 14,
                letterSpacing: 6,
                color: Color(0xFF888888),
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 48),
            // Start button
            _MenuButton(
              label: '▶  START GAME',
              color: const Color(0xFF4CAF50),
              onTap: g.startGame,
            ),
            const SizedBox(height: 48),
            // Controls
            _ControlsSection(),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _MenuButton(
      {required this.label, required this.color, required this.onTap});
  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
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
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
          decoration: BoxDecoration(
            color: _hovered
                ? widget.color.withOpacity(0.85)
                : widget.color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.4),
                blurRadius: _hovered ? 20 : 8,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Text(
            widget.label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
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

class _ControlsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDDDDDD)),
      ),
      child: Column(
        children: const [
          Text('CONTROLS',
              style: TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF555555),
                  letterSpacing: 3)),
          SizedBox(height: 12),
          _ControlRow(icon: '⬆  SPACE', label: 'Jump'),
          _ControlRow(icon: '⬇', label: 'Duck'),
          _ControlRow(icon: 'TAP', label: 'Jump / Start'),
          _ControlRow(icon: 'P / ESC', label: 'Pause'),
        ],
      ),
    );
  }
}

class _ControlRow extends StatelessWidget {
  final String icon;
  final String label;
  const _ControlRow({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 90,
            child: Text(icon,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333))),
          ),
          const SizedBox(width: 16),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'monospace', color: Color(0xFF777777))),
        ],
      ),
    );
  }
}
