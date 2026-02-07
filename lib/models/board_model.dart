// Renju board model
// 15x15 board with black (1) and white (2) stones

enum Stone { empty, black, white }

extension StoneExt on Stone {
  Stone get opponent {
    switch (this) {
      case Stone.black:
        return Stone.white;
      case Stone.white:
        return Stone.black;
      case Stone.empty:
        return Stone.empty;
    }
  }

  String get label {
    switch (this) {
      case Stone.black:
        return '黒';
      case Stone.white:
        return '白';
      case Stone.empty:
        return '空';
    }
  }
}

class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  bool get isValid => row >= 0 && row < 15 && col >= 0 && col < 15;

  @override
  bool operator ==(Object other) =>
      other is Position && other.row == row && other.col == col;

  @override
  int get hashCode => row * 15 + col;

  @override
  String toString() {
    final colLabel = String.fromCharCode('A'.codeUnitAt(0) + col);
    return '$colLabel${15 - row}';
  }
}

class BoardModel {
  static const int size = 15;

  final List<List<Stone>> _board;
  final List<Position> _moveHistory;

  BoardModel()
      : _board = List.generate(size, (_) => List.filled(size, Stone.empty)),
        _moveHistory = [];

  BoardModel.from(BoardModel other)
      : _board = List.generate(
            size, (r) => List.from(other._board[r])),
        _moveHistory = List.from(other._moveHistory);

  Stone getStone(int row, int col) => _board[row][col];
  Stone getStoneAt(Position pos) => _board[pos.row][pos.col];

  List<Position> get moveHistory => List.unmodifiable(_moveHistory);
  int get moveCount => _moveHistory.length;

  /// Current turn based on move count
  Stone get currentTurn => moveCount % 2 == 0 ? Stone.black : Stone.white;

  bool canPlace(int row, int col) {
    return row >= 0 &&
        row < size &&
        col >= 0 &&
        col < size &&
        _board[row][col] == Stone.empty;
  }

  bool canPlaceAt(Position pos) => canPlace(pos.row, pos.col);

  /// Place a stone and return true if successful
  bool placeStone(int row, int col, Stone stone) {
    if (!canPlace(row, col) || stone == Stone.empty) return false;
    _board[row][col] = stone;
    _moveHistory.add(Position(row, col));
    return true;
  }

  bool placeStoneAt(Position pos, Stone stone) =>
      placeStone(pos.row, pos.col, stone);

  /// Remove stone at position
  void removeStone(int row, int col) {
    _board[row][col] = Stone.empty;
  }

  void removeStoneAt(Position pos) => removeStone(pos.row, pos.col);

  /// Undo last move
  Position? undo() {
    if (_moveHistory.isEmpty) return null;
    final pos = _moveHistory.removeLast();
    _board[pos.row][pos.col] = Stone.empty;
    return pos;
  }

  /// Clear the board
  void clear() {
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        _board[r][c] = Stone.empty;
      }
    }
    _moveHistory.clear();
  }

  /// Check if stone at (row, col) forms five in a row
  bool checkFive(int row, int col, Stone stone) {
    const directions = [
      [0, 1],  // horizontal
      [1, 0],  // vertical
      [1, 1],  // diagonal
      [1, -1], // anti-diagonal
    ];

    for (final dir in directions) {
      int count = 1;
      // Forward
      for (int i = 1; i < 5; i++) {
        final nr = row + dir[0] * i;
        final nc = col + dir[1] * i;
        if (nr < 0 || nr >= size || nc < 0 || nc >= size) break;
        if (_board[nr][nc] != stone) break;
        count++;
      }
      // Backward
      for (int i = 1; i < 5; i++) {
        final nr = row - dir[0] * i;
        final nc = col - dir[1] * i;
        if (nr < 0 || nr >= size || nc < 0 || nc >= size) break;
        if (_board[nr][nc] != stone) break;
        count++;
      }
      if (count >= 5) return true;
    }
    return false;
  }

  /// Create a deep copy for solver use
  BoardModel copy() => BoardModel.from(this);
}
