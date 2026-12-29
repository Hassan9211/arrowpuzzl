import 'package:flutter/material.dart';

class Level {
  final int missionNumber;
  final int size;
  final int arrows;
  final int lives;
  final Color color;
  final String emoji;
  final String title;
  final bool isHard;

  const Level({
    required this.missionNumber,
    required this.size,
    required this.arrows,
    required this.lives,
    required this.color,
    required this.emoji,
    required this.title,
    required this.isHard,
  });
}

Level generateLevel(int missionNumber) {
  final n = missionNumber - 1; // 0-indexed

  // Pattern: 2 easy → 1 hard, repeating
  final posInCycle = n % 3;
  final isHard = posInCycle == 2;

  // Tier: mission jitna bara, utna hard
  // Mission 1-3: tier 0, 4-6: tier 1, 7-9: tier 2 ... har 3 missions pe ek tier upar
  final tier = (n ~/ 3).clamp(0, 11);

  // Grid size: tier ke saath badhta hai
  // Easy: 4x4 → 14x14, Hard: 5x5 → 15x15
  final int size;
  final int arrows;
  final int lives;

  if (isHard) {
    // Hard: grid 2 zyada, density zyada, lives kam
    size = (5 + (tier * 0.9).round()).clamp(5, 15);
    final density = (0.50 + tier * 0.025).clamp(0.50, 0.85);
    arrows = (size * size * density).round().clamp(8, size * size - 1);
    lives = (4 - (tier / 2.5).floor()).clamp(1, 4);
  } else {
    // Easy: chhota grid, kam arrows, zyada lives
    size = (4 + (tier * 0.8).round()).clamp(4, 14);
    final density = (0.35 + tier * 0.020).clamp(0.35, 0.75);
    arrows = (size * size * density).round().clamp(5, size * size - 2);
    lives = (5 - (tier / 3).floor()).clamp(2, 5);
  }

  // Color: tier ke saath shift hota hai (cool → warm → intense)
  final colors = [
    const Color(0xFF42A5F5), // light blue   tier 0
    const Color(0xFF26C6DA), // cyan          tier 1
    const Color(0xFF66BB6A), // green         tier 2
    const Color(0xFFD4E157), // lime          tier 3
    const Color(0xFFFFCA28), // amber         tier 4
    const Color(0xFFFFA726), // orange        tier 5
    const Color(0xFFEF5350), // red           tier 6
    const Color(0xFFEC407A), // pink          tier 7
    const Color(0xFFAB47BC), // purple        tier 8
    const Color(0xFF7E57C2), // deep purple   tier 9
    const Color(0xFF1A237E), // indigo dark   tier 10
    const Color(0xFF212121), // near black    tier 11
  ];

  final easyTitles = [
    'Starter',   // 0
    'Rookie',    // 1
    'Scout',     // 2
    'Cadet',     // 3
    'Ranger',    // 4
    'Soldier',   // 5
    'Warrior',   // 6
    'Knight',    // 7
    'Elite',     // 8
    'Champion',  // 9
    'Master',    // 10
    'Legend',    // 11
  ];

  final hardTitles = [
    'Trial',      // 0
    'Challenge',  // 1
    'Gauntlet',   // 2
    'Siege',      // 3
    'Storm',      // 4
    'Inferno',    // 5
    'Nightmare',  // 6
    'Abyss',      // 7
    'Chaos',      // 8
    'Oblivion',   // 9
    'Extinction', // 10
    'Void',       // 11
  ];

  final emojis = [
    '🔵', '🩵', '🟢', '🟡', '🟠', '🔶',
    '🔴', '🩷', '🟣', '💜', '⬛', '💠',
  ];

  return Level(
    missionNumber: missionNumber,
    size: size,
    arrows: arrows,
    lives: lives,
    color: colors[tier],
    emoji: emojis[tier],
    title: isHard ? hardTitles[tier] : easyTitles[tier],
    isHard: isHard,
  );
}
