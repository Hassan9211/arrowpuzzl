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
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: level.color,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          won ? '${level.emoji} Mission ${level.missionNumber} Complete' : '${level.emoji} Mission ${level.missionNumber} Failed',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // Result icon + heading
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: won
                            ? const Color(0xFF1565C0).withAlpha(15)
                            : Colors.red.withAlpha(15),
                        border: Border.all(
                          color: won
                              ? const Color(0xFF1565C0)
                              : Colors.redAccent,
                          width: 2.5,
                        ),
                      ),
                      child: Icon(
                        won ? Icons.check_rounded : Icons.close_rounded,
                        size: 50,
                        color: won ? const Color(0xFF1565C0) : Colors.redAccent,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      won ? 'MISSION COMPLETE' : 'MISSION FAILED',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        color: won ? const Color(0xFF1A1A1A) : Colors.redAccent,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${level.isHard ? "🔥 Hard" : "✅ Easy"} — ${level.title}  •  ${level.size}×${level.size} grid',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              if (won) ...[
                // Next mission preview
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: nextLevel.color.withAlpha(100)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(nextLevel.emoji, style: const TextStyle(fontSize: 26)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NEXT: Mission ${nextLevel.missionNumber}',
                              style: TextStyle(
                                fontSize: 13,
                                color: nextLevel.color,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${nextLevel.isHard ? "🔥 Hard" : "✅ Easy"} — ${nextLevel.title}  •  ${nextLevel.size}×${nextLevel.size}  •  ${nextLevel.arrows} arrows',
                              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _ActionButton(
                  label: 'NEXT MISSION  ▶',
                  bgColor: nextLevel.color,
                  textColor: Colors.white,
                  onTap: onNextMission,
                ),
              ] else ...[
                Center(
                  child: Text(
                    'Saari lives khatam ho gayin.\nPhir koshish karo!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey[600],
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _ActionButton(
                  label: '↩  RETRY',
                  bgColor: const Color(0xFF1565C0),
                  textColor: Colors.white,
                  onTap: onRetry,
                ),
              ],

              const SizedBox(height: 12),

              _ActionButton(
                label: 'MAIN MENU',
                bgColor: Colors.white,
                textColor: Colors.grey.shade700,
                borderColor: Colors.grey.shade300,
                onTap: onMenu,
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
  final Color bgColor;
  final Color textColor;
  final Color? borderColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.bgColor,
    required this.textColor,
    this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: borderColor != null ? Border.all(color: borderColor!) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(18),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.8,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
