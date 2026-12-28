class Mulberry32 {
  int _state;
  Mulberry32(int seed) : _state = seed & 0xFFFFFFFF;

  int _imul(int a, int b) {
    final aLow = a & 0xFFFF;
    final aHigh = (a >> 16) & 0xFFFF;
    return (aLow * b + ((aHigh * b) << 16)) & 0xFFFFFFFF;
  }

  double nextDouble() {
    _state = (_state + 0x6D2B79F5) & 0xFFFFFFFF;
    int t = _imul(_state ^ (_state >> 15), 1 | _state);
    t = ((t + _imul(t ^ (t >> 7), 61 | t)) ^ t) & 0xFFFFFFFF;
    int val = (t ^ (t >> 14)) & 0xFFFFFFFF;
    return val / 4294967296.0;
  }

  int nextInt(int max) {
    if (max <= 0) return 0;
    return (nextDouble() * max).floor();
  }
}
