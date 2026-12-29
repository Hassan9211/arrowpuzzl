import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/level.dart';
import '../models/arrow.dart';
import '../widgets/arrow_painter.dart';
import '../widgets/grid_painter.dart';
import '../widgets/beam_painter.dart';
import '../services/save_service.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  final int missionNumber;
  const GameScreen({super.key, required this.missionNumber});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late int missionNumber;
  late Level level;
  late List<Arrow> board;
  late int lives;
  int round = 0;
  bool _resultShown = false;

  Arrow? _beamArrow;
  late AnimationController _beamCtrl;
  late Animation<double> _beamAnim;

  int get remaining => board.where((a) => !a.flying).length;

  @override
  void initState() {
    super.initState();
    _beamCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _beamAnim = CurvedAnimation(parent: _beamCtrl, curve: Curves.easeOut);
    missionNumber = widget.missionNumber;
    _startMission();
  }

  @override
  void dispose() {
    _beamCtrl.dispose();
    super.dispose();
  }

  void _startMission() {
    level = generateLevel(missionNumber);
    board = generateBoard(level.size, level.arrows);
    lives = level.lives;
    round++;
    _resultShown = false;
    _beamArrow = null;
    _beamCtrl.reset();
  }

  void _onLongPressArrow(Arrow arrow) {
    if (arrow.flying || _resultShown) return;
    HapticFeedback.mediumImpact();
    if (_beamArrow == arrow) {
      setState(() {
        _beamArrow = null;
        _beamCtrl.reverse();
      });
    } else {
      setState(() => _beamArrow = arrow);
      _beamCtrl.forward(from: 0.0);
    }
  }

  void _onTapArrow(Arrow arrow) {
    if (arrow.flying || lives == 0 || _resultShown) return;

    if (_beamArrow != null) {
      setState(() {
        _beamArrow = null;
        _beamCtrl.reverse();
      });
      return;
    }

    if (isPathClear(board, arrow.x, arrow.y, arrow.dir, level.size)) {
      setState(() => arrow.flying = true);
      if (remaining == 0) {
        _resultShown = true;
        Future.delayed(
          const Duration(milliseconds: 500),
          () => _goToResult(won: true),
        );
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

    if (won) {
      SaveService.getInstance()
          .then((save) => save.onMissionComplete(capturedMission));
    }

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (ctx, anim, secAnim) => ResultScreen(
          won: won,
          level: capturedLevel,
          onNextMission: () {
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
            Navigator.of(ctx).pop();
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        transitionsBuilder: (ctx, anim, secAnim, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: level.color,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Text(level.emoji),
            const SizedBox(width: 8),
            Text(
              'Mission ${level.missionNumber}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(40),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                level.isHard ? '🔥 HARD' : '✅ EASY',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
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
        child: GestureDetector(
          onTap: () {
            if (_beamArrow != null) {
              setState(() {
                _beamArrow = null;
                _beamCtrl.reverse();
              });
            }
          },
          behavior: HitTestBehavior.translucent,
          child: Column(
            children: [
              _buildStatusBar(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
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
      ),
    );
  }

  Widget _buildStatusBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.north_east_rounded, size: 15, color: level.color),
              const SizedBox(width: 5),
              Text(
                '$remaining arrows left',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Row(
            children: List.generate(
              level.lives,
              (i) => Padding(
                padding: const EdgeInsets.only(left: 3),
                child: Icon(
                  i < lives ? Icons.favorite : Icons.favorite_border,
                  color: Colors.redAccent,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoard(double cell) {
    final beamArrow = _beamArrow;

    // Beam length calculation
    int beamCellCount = 0;
    bool beamBlocked = false;

    if (beamArrow != null) {
      var cx = beamArrow.x + beamArrow.dir.dx;
      var cy = beamArrow.y + beamArrow.dir.dy;
      while (cx >= 0 && cy >= 0 && cx < level.size && cy < level.size) {
        beamCellCount++;
        if (board.any((a) => !a.flying && a.x == cx && a.y == cy)) {
          beamBlocked = true;
          break;
        }
        cx += beamArrow.dir.dx;
        cy += beamArrow.dir.dy;
      }
    }

    return Stack(
      key: ValueKey(round),
      clipBehavior: Clip.hardEdge,
      children: [
        // White background only
        SizedBox(
          width: cell * level.size,
          height: cell * level.size,
          child: CustomPaint(
            painter: GridPainter(size: level.size, cell: cell),
          ),
        ),

        // Laser beam
        if (beamArrow != null && beamCellCount > 0)
          AnimatedBuilder(
            animation: _beamAnim,
            builder: (context, child) {
              return Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: BeamPainter(
                      dir: beamArrow.dir,
                      blocked: beamBlocked,
                      progress: _beamAnim.value,
                      beamCells: beamCellCount,
                      cellSize: cell,
                      originX: beamArrow.x * cell,
                      originY: beamArrow.y * cell,
                    ),
                  ),
                ),
              );
            },
          ),

        // Arrows — no box, no border, no background
        for (final arrow in board)
          AnimatedPositioned(
            key: ObjectKey(arrow),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeIn,
            left: (arrow.x +
                    (arrow.flying ? arrow.dir.dx * (level.size + 1) : 0)) *
                cell,
            top: (arrow.y +
                    (arrow.flying ? arrow.dir.dy * (level.size + 1) : 0)) *
                cell,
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
                  onLongPress: () => _onLongPressArrow(arrow),
                  child: CustomPaint(
                    painter: ArrowPainter(
                      dir: arrow.dir,
                      blocked: arrow.blocked,
                      highlighted: _beamArrow == arrow,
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
