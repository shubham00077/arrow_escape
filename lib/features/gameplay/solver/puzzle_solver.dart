import '../models/arrow.dart';
import '../models/point_2d.dart';

class SolveResult {
  final bool isSolvable;
  final List<int> solutionOrder;
  final int solutionDepth;
  final int? optimalNextArrowId;

  const SolveResult({
    required this.isSolvable,
    required this.solutionOrder,
    required this.solutionDepth,
    this.optimalNextArrowId,
  });
}

class PuzzleSolver {
  final int width;
  final int height;
  final List<bool> mask;

  PuzzleSolver({
    required this.width,
    required this.height,
    required this.mask,
  });

  List<Point2D> rayCells(Point2D p, Point2D d) {
    final List<Point2D> r = [];
    int x = p.x + d.x;
    int y = p.y + d.y;
    while (x >= 0 && y >= 0 && x < width && y < height) {
      r.add(Point2D(x, y));
      x += d.x;
      y += d.y;
    }
    return r;
  }

  bool isRayClear(Arrow a, List<int> ownMatrix) {
    final exitCells = rayCells(a.pts.last, a.d);
    return exitCells.every((cell) => ownMatrix[cell.y * width + cell.x] < 0);
  }

  SolveResult solve(List<Arrow> initialArrows, List<int> initialOwn) {
    final int totalArrows = initialArrows.length;
    if (totalArrows == 0) {
      return const SolveResult(
        isSolvable: true,
        solutionOrder: [],
        solutionDepth: 0,
      );
    }

    final List<int> ownCopy = List<int>.from(initialOwn);
    final Set<int> remainingArrowIds = initialArrows.where((a) => a.alive).map((a) => a.id).toSet();
    final Map<int, Arrow> arrowMap = {for (var a in initialArrows) a.id: a};
    final List<int> order = [];

    while (remainingArrowIds.isNotEmpty) {
      int? freeId;
      for (final id in remainingArrowIds) {
        final arrow = arrowMap[id]!;
        if (isRayClear(arrow, ownCopy)) {
          freeId = id;
          break;
        }
      }

      if (freeId == null) {
        // Deadlock reached: no arrow can exit!
        return SolveResult(
          isSolvable: false,
          solutionOrder: order,
          solutionDepth: order.length,
          optimalNextArrowId: order.isNotEmpty ? order.first : null,
        );
      }

      // Remove the free arrow from occupancy grid
      final freeArrow = arrowMap[freeId]!;
      for (final pt in freeArrow.pts) {
        ownCopy[pt.y * width + pt.x] = -1;
      }

      remainingArrowIds.remove(freeId);
      order.add(freeId);
    }

    return SolveResult(
      isSolvable: true,
      solutionOrder: order,
      solutionDepth: order.length,
      optimalNextArrowId: order.isNotEmpty ? order.first : null,
    );
  }
}
