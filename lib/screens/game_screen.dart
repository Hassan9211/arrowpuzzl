import 'package:flutter/material.dart';
import '../models/level.dart';
import '../models/arrow.dart';
import '../widgets/arrow_painter.dart';
import '../widgets/grid_painter.dart';
import '../services/save_service.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  final int missionNumber;
  const GameScreen({super.key, required this.missionNumber});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late int missionNumber;
  late Level level;
  late List<Arrow> board;
  late int lives;
  int round = 0;
  bool _resultShown = false;

  int get remaining => board.where((a) => !a.flying).length;

  @override
  void initState() {
    super.initState();
    missionNumber = widget.missionNumber;
    _startMission();
  }

  void _startMission() {
    level = generateLevel(missionNumber);
    board = generateBoard(level.size, level.arrows);
    lives = level.lives;
    round++;
    _resultShown = false;
  }

  void _onTapArrow(Arrow arrow) {
    if (arrow.flying || lives == 0 || _resultShown) return;

    if (isPathClear(board, arrow.x, arrow.y, arrow.dir, level.size)) {
      setState(() => arrow.flying = true);
      if (remaining == 0) {
        _resultShown = true;
        Future.delayed(const Duration(milliseconds: 500), () => _goToResult(won: true));
      }
    } else {
      setState(() {
        lives--;
        arrow.blocked = true;
      });
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        setState(() => arrow.blocked = false);
        if (lives == 0 && !_resultShown) {
          _resultShown = true;
          _goToResult(won: false);
        }
      });
    }
  }

  void _goToResult({required bool won}) {
    if (!mounted) return;
    final capturedMission = missionNumber;
    final capturedLevel = level;

    // Mission complete hone pe save karo
    if (won) {
      SaveService.getInstance().then((save) => save.onMissionComplete(capturedMission));
    }

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (ctx, anim, secAnim) => ResultScreen(
          won: won,
          level: capturedLevel,
          onNextMission: () {
            // Pop result screen, replace game screen with next mission
            Navigator.of(ctx).pop();
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => GameScreen(missionNumber: capturedMission + 1),
              ),
            );
          },
          onRetry: () {
            Navigator.of(ctx).pop();
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => GameScreen(missionNumber: capturedMission),
              ),
            );
          },
          onMenu: () {
            // Pop all the way back to home
            Navigator.of(ctx).pop();
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        transitionsBuilder: (ctx, anim, secAnim, child) => FadeTransition(
          opacity: anim,
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Text(level.emoji),
            const SizedBox(width: 8),
            Text(
              'Mission ${level.missionNumber}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: level.color.withAlpha(35),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: level.color.withAlpha(70)),
              ),
              child: Text(
                level.title,
                style: TextStyle(fontSize: 11, color: level.color),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'New puzzle',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(_startMission),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildStatusBar(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final cellSize = constraints.maxWidth / level.size;
                        return _buildBoard(cellSize);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.north_east_rounded, size: 15, color: level.color),
              const SizedBox(width: 5),
              Text(
                '$remaining left',
                style: const TextStyle(fontSize: 14, color: Colors.white60),
              ),
            ],
          ),
          Row(
            children: List.generate(level.lives, (i) => Padding(
              padding: const EdgeInsets.only(left: 3),
              child: Icon(
                i < lives ? Icons.favorite : Icons.favorite_border,
                color: Colors.redAccent,
                size: 19,
              ),
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildBoard(double cell) {
    return Stack(
      key: ValueKey(round),
      clipBehavior: Clip.hardEdge,
      children: [
        // Faint grid
        SizedBox(
          width: cell * level.size,
          height: cell * level.size,
          child: CustomPaint(
            painter: GridPainter(size: level.size, cell: cell),
          ),
        ),

        // Arrows — NO box/border/background, just the raw arrow line
        for (final arrow in board)
          AnimatedPositioned(
            key: ObjectKey(arrow),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeIn,
            left: (arrow.x + (arrow.flying ? arrow.dir.dx * (level.size + 1) : 0)) * cell,
            top:  (arrow.y + (arrow.flying ? arrow.dir.dy * (level.size + 1) : 0)) * cell,
            width: cell,
            height: cell,
            child: IgnorePointer(
              ignoring: arrow.flying,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 350),
                opacity: arrow.flying ? 0 : 1,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onTapArrow(arrow),
                  child: CustomPaint(
                    painter: ArrowPainter(
                      dir: arrow.dir,
                      color: arrow.blocked ? Colors.redAccent : Colors.white,
                      blocked: arrow.blocked,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
