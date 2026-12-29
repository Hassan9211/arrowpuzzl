import 'package:flutter/material.dart';
import 'game_screen.dart';
import '../services/save_service.dart';
import '../models/level.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late SaveService _save;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _save = await SaveService.getInstance();
    if (mounted) setState(() => _loaded = true);
  }

  int get _highestMission => _save.highestMission;

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final savedLevel = generateLevel(_highestMission);
    final hasSave = _highestMission > 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // Title
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.north_east_rounded, size: 60, color: Color(0xFF1A1A1A)),
                    SizedBox(height: 12),
                    Text(
                      'ARROW ESCAPE',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Unlimited Missions',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black38,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ---- Continue card (sirf tab dikhao jab save ho) ----
              if (hasSave) ...[
                _ContinueCard(
                  level: savedLevel,
                  onTap: () => _go(context, _highestMission),
                ),
                const SizedBox(height: 14),
              ],

              // ---- New Game ----
              _MenuButton(
                label: hasSave ? 'NEW GAME' : 'START',
                sub: 'Mission 1 — Rookie',
                color: hasSave ? Colors.white38 : Colors.white,
                onTap: () => _confirmNewGame(context),
              ),
              const SizedBox(height: 12),

              // ---- Pick mission ----
              _MenuButton(
                label: 'JUMP TO MISSION',
                sub: 'Mission 1 → $_highestMission unlocked',
                color: const Color(0xFFFFB703),
                onTap: () => _pickMission(context),
              ),
              const SizedBox(height: 12),

              // ---- Hard mode ----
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
    ).then((_) {
      // Wapas aane pe refresh karo taake continue card update ho
      if (mounted) setState(() {});
    });
  }

  Future<void> _confirmNewGame(BuildContext context) async {
    if (_highestMission <= 1) {
      _go(context, 1);
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Start New Game?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Tumhari progress Mission $_highestMission tak hai.\nNew game Mission 1 se shuru hogi lekin progress save rahegi.',
          style: const TextStyle(color: Colors.white60, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Start'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) _go(context, 1);
  }

  Future<void> _pickMission(BuildContext context) async {
    final controller = TextEditingController(text: '$_highestMission');
    final result = await showDialog<int>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Mission Select', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Unlocked: 1 — $_highestMission',
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: const TextStyle(color: Colors.white, fontSize: 22),
              decoration: const InputDecoration(
                hintText: 'Mission number',
                hintStyle: TextStyle(color: Colors.white24),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
              onSubmitted: (val) {
                final n = int.tryParse(val);
                if (n != null && n >= 1 && n <= _highestMission) {
                  Navigator.pop(ctx, n);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              final n = int.tryParse(controller.text);
              if (n != null && n >= 1 && n <= _highestMission) {
                Navigator.pop(ctx, n);
              }
            },
            child: const Text('GO'),
          ),
        ],
      ),
    );
    if (result != null && context.mounted) _go(context, result);
  }
}

// ---- Continue Card ----

class _ContinueCard extends StatelessWidget {
  final Level level;
  final VoidCallback onTap;

  const _ContinueCard({required this.level, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: level.color.withAlpha(18),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: level.color.withAlpha(100), width: 1.5),
        ),
        child: Row(
          children: [
            Text(level.emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CONTINUE',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white38,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Mission ${level.missionNumber} — ${level.title}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${level.size}×${level.size} grid  •  ${level.arrows} arrows  •  ${level.lives} lives',
                    style: TextStyle(fontSize: 12, color: level.color.withAlpha(180)),
                  ),
                ],
              ),
            ),
            Icon(Icons.play_arrow_rounded, size: 32, color: level.color),
          ],
        ),
      ),
    );
  }
}

// ---- Menu Button ----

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
    final isDim = color == Colors.white38;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: isWhite
              ? Colors.white
              : isDim
                  ? Colors.white.withAlpha(8)
                  : color.withAlpha(18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isWhite
                ? Colors.white
                : isDim
                    ? Colors.white24
                    : color.withAlpha(100),
            width: 1.2,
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
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.8,
                      color: isWhite
                          ? Colors.black
                          : isDim
                              ? Colors.white38
                              : color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: 11,
                      color: isWhite
                          ? Colors.black45
                          : isDim
                              ? Colors.white24
                              : color.withAlpha(140),
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: isWhite
                  ? Colors.black38
                  : isDim
                      ? Colors.white24
                      : color.withAlpha(140),
            ),
          ],
        ),
      ),
    );
  }
}
