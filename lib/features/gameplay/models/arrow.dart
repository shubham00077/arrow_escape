import 'point_2d.dart';

class Arrow {
  final int id;
  final List<Point2D> pts;
  final Point2D d;
  final double l;
  final int ci;
  bool alive;
  double? animStartTime;
  bool done;
  double flashUntilTime;
  int rayLength;
  List<Point2D> extPts;

  Arrow({
    required this.id,
    required this.pts,
    required this.d,
    required this.l,
    required this.ci,
    this.alive = true,
    this.animStartTime,
    this.done = false,
    this.flashUntilTime = 0.0,
    this.rayLength = 0,
    List<Point2D>? extPts,
  }) : extPts = extPts ?? [];
}
