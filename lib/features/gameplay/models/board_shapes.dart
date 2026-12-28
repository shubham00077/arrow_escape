class BoardShape {
  final String id;
  final String name;
  final int width;
  final int height;
  final List<String> asciiGrid;

  const BoardShape({
    required this.id,
    required this.name,
    required this.width,
    required this.height,
    required this.asciiGrid,
  });

  List<bool> getMask() {
    final List<bool> mask = List<bool>.filled(width * height, false);
    for (int y = 0; y < height && y < asciiGrid.length; y++) {
      final line = asciiGrid[y];
      for (int x = 0; x < width && x < line.length; x++) {
        if (line[x] == '#') {
          mask[y * width + x] = true;
        }
      }
    }
    return mask;
  }

  static const List<BoardShape> shapes = [
    // 1. Knight / Horse Silhouette
    BoardShape(
      id: 'knight',
      name: 'Horse',
      width: 14,
      height: 16,
      asciiGrid: [
        '....######....',
        '..##########..',
        '.############.',
        '#############.',
        '######........',
        '######........',
        '########......',
        '##########....',
        '.###########..',
        '..############',
        '..############',
        '..############',
        '..############',
        '..############',
        '..############',
        '..############',
      ],
    ),
    // 2. Bird / Eagle Silhouette
    BoardShape(
      id: 'bird',
      name: 'Eagle',
      width: 16,
      height: 14,
      asciiGrid: [
        '......####......',
        '.....######.....',
        '....########....',
        '..############..',
        '.##############.',
        '################',
        '################',
        '.##############.',
        '..############..',
        '...##########...',
        '....########....',
        '.....######.....',
        '......####......',
        '.......##.......',
      ],
    ),
    // 3. Dolphin Silhouette
    BoardShape(
      id: 'dolphin',
      name: 'Dolphin',
      width: 16,
      height: 16,
      asciiGrid: [
        '.....######.....',
        '....########....',
        '..############..',
        '.##############.',
        '################',
        '################',
        '.##############.',
        '..############..',
        '....########....',
        '......######....',
        '.......####.....',
        '........##......',
        '.......####.....',
        '......######....',
        '.....########...',
        '....##########..',
      ],
    ),
    // 4. Snake S-Curve
    BoardShape(
      id: 'snake',
      name: 'Snake',
      width: 14,
      height: 16,
      asciiGrid: [
        '..##########..',
        '.############.',
        '#############.',
        '#############.',
        '######........',
        '######........',
        '..##########..',
        '..##########..',
        '........######',
        '........######',
        '#############.',
        '#############.',
        '.############.',
        '..##########..',
        '....######....',
        '.....####.....',
      ],
    ),
    // 5. Saturn Ringed Planet
    BoardShape(
      id: 'saturn',
      name: 'Saturn',
      width: 16,
      height: 14,
      asciiGrid: [
        '......####......',
        '.....######.....',
        '...##########...',
        '..############..',
        '################',
        '################',
        '################',
        '################',
        '################',
        '..############..',
        '...##########...',
        '.....######.....',
        '......####......',
        '.......##.......',
      ],
    ),
    // 6. Heart / Love Shape
    BoardShape(
      id: 'heart',
      name: 'Heart',
      width: 14,
      height: 14,
      asciiGrid: [
        '..####..####..',
        '.######.######.',
        '###############',
        '###############',
        '###############',
        '.#############.',
        '..###########..',
        '...#########...',
        '....#######....',
        '.....#####.....',
        '......###......',
        '.......#.......',
        '...............',
        '...............',
      ],
    ),
  ];

  static BoardShape getForLevel(int level) {
    final idx = (level - 1) % shapes.length;
    return shapes[idx];
  }
}
