import 'package:flutter/material.dart';

class Level {
  final int missionNumber;
  final int size;
  final int arrows;
  final int lives;
  final Color color;
  final String emoji;
  final String title;

  const Level({
    required this.missionNumber,
    required this.size,
    required this.arrows,
    required this.lives,
    required this.color,
    required this.emoji,
    required this.title,
  });
}

/// Unlimited missions — har number pe naya level generate hota hai.
Level generateLevel(int missionNumber) {
  // Mission 1 se shuru, har 5 missions pe difficulty ek step upar.
  final tier = ((missionNumber - 1) ~/ 5).clamp(0, 7);

  final size = 5 + tier;           // 5x5 → 12x12
  final density = 0.40 + tier * 0.04; // grid ka kitna bhar'na hai
  final arrows = (size * size * density).round().clamp(8, size * size - 1);
  final lives = (5 - tier ~/ 2).clamp(2, 5);

  final colors = [
    const Color(0xFF2EC4B6),
    const Color(0xFF00D4FF),
    const Color(0xFFFFB703),
    const Color(0xFFFF6D00),
    const Color(0xFFFF5D73),
    const Color(0xFFBB86FC),
    const Color(0xFFFF1744),
    const Color(0xFFFFFFFF),
  ];
  final emojis = ['🟢', '🔵', '🟡', '🟠', '🔴', '💜', '🔥', '⚡'];
  final titles = ['Rookie', 'Scout', 'Ranger', 'Warrior', 'Elite', 'Master', 'Legend', 'Ghost'];

  return Level(
    missionNumber: missionNumber,
    size: size,
    arrows: arrows,
    lives: lives,
    color: colors[tier],
    emoji: emojis[tier],
    title: titles[tier],
  );
}
