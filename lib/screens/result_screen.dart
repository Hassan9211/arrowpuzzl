import 'package:flutter/material.dart';
import '../models/level.dart';

class ResultScreen extends StatelessWidget {
  final bool won;
  final Level level;
  final VoidCallback onNextMission;
  final VoidCallback onRetry;
  final VoidCallback onMenu;

  const ResultScreen({
    super.key,
    required this.won,
    required this.level,
    required this.onNextMission,
    required this.onRetry,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    final nextLevel = generateLevel(level.missionNumber + 1);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // Result heading
              Center(
                child: Column(
                  children: [
                    Text(
                      won ? '✓' : '✕',
                      style: TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.w900,
                        color: won ? Colors.white : Colors.redAccent,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      won ? 'MISSION COMPLETE' : 'MISSION FAILED',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${level.emoji}  Mission ${level.missionNumber} — ${level.title}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white38,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              if (won) ...[
                // Next mission preview card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: nextLevel.color.withAlpha(15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: nextLevel.color.withAlpha(80)),
                  ),
                  child: Row(
                    children: [
                      Text(nextLevel.emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NEXT: Mission ${nextLevel.missionNumber}',
                              style: TextStyle(
                                fontSize: 13,
                                color: nextLevel.color,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${nextLevel.title}  •  ${nextLevel.size}×${nextLevel.size} grid  •  ${nextLevel.arrows} arrows',
                              style: const TextStyle(fontSize: 12, color: Colors.white38),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Next mission button
                _ActionButton(
                  label: 'NEXT MISSION',
                  color: nextLevel.color,
                  onTap: onNextMission,
                ),
              ] else ...[
                // Fail message
                Center(
                  child: Text(
                    'Saari lives khatam.\nPhir try karo — tum kar sakte ho!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, color: Colors.white38, height: 1.6),
                  ),
                ),
                const SizedBox(height: 24),

                _ActionButton(
                  label: 'RETRY',
                  color: Colors.white,
                  onTap: onRetry,
                ),
              ],

              const SizedBox(height: 12),

              // Menu button always visible
              GestureDetector(
                onTap: onMenu,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: const Center(
                    child: Text(
                      'MAIN MENU',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: Colors.white38,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWhite = color == Colors.white;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isWhite ? Colors.white : color.withAlpha(25),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isWhite ? Colors.white : color,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.5,
              color: isWhite ? Colors.black : color,
            ),
          ),
        ),
      ),
    );
  }
}
