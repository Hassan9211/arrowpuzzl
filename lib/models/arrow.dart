import 'dart:math';

enum Dir {
  up(0, -1),
  down(0, 1),
  left(-1, 0),
  right(1, 0);

  final int dx, dy;
  const Dir(this.dx, this.dy);
}

class Arrow {
  final int x, y;
  final Dir dir;
  bool flying = false;
  bool blocked = false;

  Arrow(this.x, this.y, this.dir);
}

/// Arrow ke aage edge tak saaf raasta hai ya nahi.
bool isPathClear(List<Arrow> board, int x, int y, Dir dir, int size) {
  var cx = x + dir.dx;
  var cy = y + dir.dy;
  while (cx >= 0 && cy >= 0 && cx < size && cy < size) {
    if (board.any((a) => !a.flying && a.x == cx && a.y == cy)) return false;
    cx += dir.dx;
    cy += dir.dy;
  }
  return true;
}

/// Arrow ke straight path mein jo cells hain unka set return karo
/// (sirf us arrow ki apni cell nahi — woh cells jo highlight hongi).
/// Blocked arrows bhi path mein dikhen (red border wali cells).
Set<String> getPathCells(int x, int y, Dir dir, int size) {
  final cells = <String>{};
  var cx = x + dir.dx;
  var cy = y + dir.dy;
  while (cx >= 0 && cy >= 0 && cx < size && cy < size) {
    cells.add('$cx,$cy');
    cx += dir.dx;
    cy += dir.dy;
  }
  return cells;
}

List<Arrow> generateBoard(int size, int arrowCount) {
  final random = Random();
  final board = <Arrow>[];
  final cells = List.generate(size * size, (i) => i)..shuffle(random);

  while (board.length < arrowCount) {
    var placed = false;
    for (final cell in cells) {
      final x = cell % size;
      final y = cell ~/ size;
      if (board.any((a) => a.x == x && a.y == y)) continue;

      final options = Dir.values
          .where((d) => isPathClear(board, x, y, d, size))
          .toList();
      if (options.isEmpty) continue;

      board.add(Arrow(x, y, options[random.nextInt(options.length)]));
      placed = true;
      break;
    }
    if (!placed) break;
    cells.shuffle(random);
  }
  return board;
}
