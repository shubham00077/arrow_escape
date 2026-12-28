class Particle {
  double x;
  double y;
  double vx;
  double vy;
  double life;
  double gravity;
  double rate;
  double size;
  int colorIndex;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.gravity,
    required this.rate,
    required this.size,
    required this.colorIndex,
  });
}
