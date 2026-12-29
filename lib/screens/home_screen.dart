import 'package:flutter/material.dart';
import 'game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // Title area
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.north_east_rounded, size: 64, color: Colors.white),
                    SizedBox(height: 14),
                    Text(
                      'ARROW ESCAPE',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Unlimited Missions',
                      style: TextStyle(fontSize: 14, color: Colors.white38, letterSpacing: 1.5),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Buttons
              _MenuButton(
                label: 'START',
                sub: 'Mission 1 — Rookie',
                color: Colors.white,
                onTap: () => _go(context, 1),
              ),
              const SizedBox(height: 14),
              _MenuButton(
                label: 'JUMP IN',
                sub: 'Pick any mission number',
                color: const Color(0xFFFFB703),
                onTap: () => _pickMission(context),
              ),
              const SizedBox(height: 14),
              _MenuButton(
                label: 'HARD MODE',
                sub: 'Start from Mission 25',
                color: const Color(0xFFFF5D73),
                onTap: () => _go(context, 25),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  void _go(BuildContext context, int mission) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GameScreen(missionNumber: mission)),
    );
  }

  Future<void> _pickMission(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<int>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Pick Mission', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 22),
          decoration: const InputDecoration(
            hintText: '1 — ∞',
            hintStyle: TextStyle(color: Colors.white38),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          onSubmitted: (val) {
            final n = int.tryParse(val);
            if (n != null && n > 0) Navigator.pop(ctx, n);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
            onPressed: () {
              final n = int.tryParse(controller.text);
              if (n != null && n > 0) Navigator.pop(ctx, n);
            },
            child: const Text('GO'),
          ),
        ],
      ),
    );
    if (result != null && context.mounted) _go(context, result);
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final String sub;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.sub,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWhite = color == Colors.white;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        decoration: BoxDecoration(
          color: isWhite ? Colors.white : color.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isWhite ? Colors.white : color.withAlpha(120),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      color: isWhite ? Colors.black : color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: 12,
                      color: isWhite ? Colors.black54 : color.withAlpha(160),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: isWhite ? Colors.black45 : color.withAlpha(160),
            ),
          ],
        ),
      ),
    );
  }
}
