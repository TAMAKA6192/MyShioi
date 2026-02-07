// Four-Chase (四追い / Shi-oi) Win Solver for Renju
//
// A "four" is a pattern where a player has 4 stones in a line with one empty
// spot that would complete five. A "four-chase" win is achieved by making
// consecutive fours that the opponent must block, eventually leading to
// a double-four or a five.
//
// This solver uses depth-first search with alpha-beta style pruning.

import '../models/board_model.dart';

/// Represents a single step in the four-chase sequence
class SolverStep {
  final Position attackMove;    // Attacker's four-making move
  final Position? defenseMove;  // Defender's forced block (null if final winning move)
  final String description;

  const SolverStep({
    required this.attackMove,
    this.defenseMove,
    required this.description,
  });
}

/// Result of the solver
class SolverResult {
  final bool found;
  final List<SolverStep> steps;
  final String message;
  final int nodesSearched;

  const SolverResult({
    required this.found,
    required this.steps,
    required this.message,
    required this.nodesSearched,
  });
}

/// Direction vectors for line scanning
const List<List<int>> _directions = [
  [0, 1],  // horizontal
  [1, 0],  // vertical
  [1, 1],  // diagonal
  [1, -1], // anti-diagonal
];

class FourChaseSolver {
  final BoardModel _board;
  final Stone _attacker;
  final int _maxDepth;
  int _nodesSearched = 0;

  // Cache for line patterns to speed up search
  final Map<int, List<_FourInfo>> _fourCache = {};

  FourChaseSolver({
    required BoardModel board,
    required Stone attacker,
    int maxDepth = 100,
  })  : _board = board.copy(),
        _attacker = attacker,
        _maxDepth = maxDepth;

  Stone get _defender => _attacker.opponent;

  /// Main entry point: find a four-chase winning sequence
  SolverResult solve() {
    _nodesSearched = 0;
    _fourCache.clear();

    final steps = <SolverStep>[];
    final found = _search(0, steps);

    return SolverResult(
      found: found,
      steps: List.unmodifiable(steps),
      message: found
          ? '四追い勝ちを発見！ ${steps.length}手で勝利'
          : '四追い勝ちは見つかりませんでした（探索ノード: $_nodesSearched）',
      nodesSearched: _nodesSearched,
    );
  }

  /// Recursive DFS search for four-chase win
  bool _search(int depth, List<SolverStep> steps) {
    _nodesSearched++;

    if (depth > _maxDepth) return false;

    // Find all possible "four" moves for the attacker
    final fours = _findAllFours(_attacker);

    if (fours.isEmpty) return false;

    // Sort: prefer fours closer to center and existing stones
    fours.sort((a, b) => _evaluateFour(b).compareTo(_evaluateFour(a)));

    for (final four in fours) {
      final attackPos = four.emptyPos;

      // Place attacker's stone to make a four
      _board.placeStoneAt(attackPos, _attacker);

      // Check if this move directly makes five (win!)
      if (_board.checkFive(attackPos.row, attackPos.col, _attacker)) {
        steps.add(SolverStep(
          attackMove: attackPos,
          defenseMove: null,
          description: '${_attacker.label}$attackPos → 五連完成！',
        ));
        _board.removeStoneAt(attackPos);
        return true;
      }

      // After placing this stone, check if attacker now has a "straight four"
      // (open four / 活四) or "double four" (二つの四) which is immediately winning
      // Check for double-four: attacker has 2+ fours from this position
      final activeFours = _findActiveFours(_attacker);

      if (activeFours.length >= 2) {
        // Double four - opponent can only block one, attacker wins
        steps.add(SolverStep(
          attackMove: attackPos,
          defenseMove: null,
          description: '${_attacker.label}$attackPos → 四々（ダブルフォー）で勝ち！',
        ));
        _board.removeStoneAt(attackPos);
        return true;
      }

      if (activeFours.length == 1) {
        // Exactly one four on the board - defender must block it
        final defensePos = activeFours[0].emptyPos;

        // Defender blocks
        _board.placeStoneAt(defensePos, _defender);

        // Check if defender's block creates five for defender (defender wins by blocking)
        if (_board.checkFive(defensePos.row, defensePos.col, _defender)) {
          _board.removeStoneAt(defensePos);
          _board.removeStoneAt(attackPos);
          continue; // This line doesn't work, try next
        }

        // Recurse: can attacker continue the four-chase?
        final found = _search(depth + 1, steps);

        if (found) {
          steps.insert(0, SolverStep(
            attackMove: attackPos,
            defenseMove: defensePos,
            description: '${_attacker.label}$attackPos（四）→ ${_defender.label}$defensePos（止め）',
          ));
          _board.removeStoneAt(defensePos);
          _board.removeStoneAt(attackPos);
          return true;
        }

        _board.removeStoneAt(defensePos);
      }

      _board.removeStoneAt(attackPos);
    }

    return false;
  }

  /// Find all possible positions where placing a stone creates a "four"
  /// A "four" = a line pattern where 3 stones + 1 empty + attacker placing = 4 in line
  /// with one more empty that would complete five
  List<_FourInfo> _findAllFours(Stone stone) {
    final fours = <_FourInfo>[];
    final seen = <int>{};

    for (int r = 0; r < 15; r++) {
      for (int c = 0; c < 15; c++) {
        if (_board.getStone(r, c) != Stone.empty) continue;

        // Try placing stone here and check if it creates a four
        _board.placeStone(r, c, stone);

        for (final dir in _directions) {
          final fourInfo = _checkLineFour(r, c, dir[0], dir[1], stone);
          if (fourInfo != null) {
            final key = fourInfo.emptyPos.hashCode * 1000 +
                r * 100 + c + dir[0] * 10 + dir[1];
            if (!seen.contains(key)) {
              seen.add(key);
              // The "empty pos" is where we place, the four-info tells us
              // this is a valid four-making move
              fours.add(_FourInfo(
                emptyPos: Position(r, c),
                direction: dir,
                line: fourInfo.line,
              ));
            }
          }
        }

        _board.removeStone(r, c);
      }
    }

    return fours;
  }

  /// Find all "active" fours on the board (existing fours that need to be blocked)
  List<_FourInfo> _findActiveFours(Stone stone) {
    final fours = <_FourInfo>[];

    for (int r = 0; r < 15; r++) {
      for (int c = 0; c < 15; c++) {
        if (_board.getStone(r, c) != stone) continue;

        for (final dir in _directions) {
          final fourInfo = _checkActiveLineFour(r, c, dir[0], dir[1], stone);
          if (fourInfo != null) {
            // Avoid duplicates
            bool isDup = false;
            for (final existing in fours) {
              if (existing.emptyPos == fourInfo.emptyPos &&
                  existing.direction[0] == fourInfo.direction[0] &&
                  existing.direction[1] == fourInfo.direction[1]) {
                isDup = true;
                break;
              }
            }
            if (!isDup) {
              fours.add(fourInfo);
            }
          }
        }
      }
    }

    return fours;
  }

  /// Check if position (r,c) with stone placed forms a line of exactly 4
  /// with exactly one empty endpoint that would complete five
  _FourInfo? _checkLineFour(int r, int c, int dr, int dc, Stone stone) {
    // Count stones in this direction through (r,c)
    final line = <Position>[Position(r, c)];

    // Forward
    for (int i = 1; i < 5; i++) {
      final nr = r + dr * i;
      final nc = c + dc * i;
      if (nr < 0 || nr >= 15 || nc < 0 || nc >= 15) break;
      if (_board.getStone(nr, nc) != stone) break;
      line.add(Position(nr, nc));
    }

    // Backward
    for (int i = 1; i < 5; i++) {
      final nr = r - dr * i;
      final nc = c - dc * i;
      if (nr < 0 || nr >= 15 || nc < 0 || nc >= 15) break;
      if (_board.getStone(nr, nc) != stone) break;
      line.insert(0, Position(nr, nc));
    }

    // Must have exactly 4 in a row
    if (line.length != 4) return null;

    // Check endpoints for exactly one empty space to complete five
    final emptyEnds = <Position>[];

    // Check forward end
    final fwdR = line.last.row + dr;
    final fwdC = line.last.col + dc;
    if (fwdR >= 0 && fwdR < 15 && fwdC >= 0 && fwdC < 15 &&
        _board.getStone(fwdR, fwdC) == Stone.empty) {
      emptyEnds.add(Position(fwdR, fwdC));
    }

    // Check backward end
    final bwdR = line.first.row - dr;
    final bwdC = line.first.col - dc;
    if (bwdR >= 0 && bwdR < 15 && bwdC >= 0 && bwdC < 15 &&
        _board.getStone(bwdR, bwdC) == Stone.empty) {
      emptyEnds.add(Position(bwdR, bwdC));
    }

    // A "four" needs at least one empty end
    if (emptyEnds.isEmpty) return null;

    return _FourInfo(
      emptyPos: Position(r, c), // placeholder, actual empty is at endpoints
      direction: [dr, dc],
      line: line,
    );
  }

  /// Check if there's an active four starting from (r,c) in direction (dr,dc)
  /// An active four = 4 consecutive stones with exactly 1 empty to make five
  _FourInfo? _checkActiveLineFour(
      int r, int c, int dr, int dc, Stone stone) {
    final line = <Position>[Position(r, c)];

    // Forward only (to avoid double counting)
    for (int i = 1; i < 5; i++) {
      final nr = r + dr * i;
      final nc = c + dc * i;
      if (nr < 0 || nr >= 15 || nc < 0 || nc >= 15) break;
      if (_board.getStone(nr, nc) != stone) break;
      line.add(Position(nr, nc));
    }

    if (line.length < 4) return null;

    // Take exactly 4 stones
    if (line.length > 4) {
      // If 5 or more, it's already five - not a four
      return null;
    }

    // Check for empty spots at the ends that would complete five
    final emptyEnds = <Position>[];

    final fwdR = line.last.row + dr;
    final fwdC = line.last.col + dc;
    if (fwdR >= 0 && fwdR < 15 && fwdC >= 0 && fwdC < 15 &&
        _board.getStone(fwdR, fwdC) == Stone.empty) {
      emptyEnds.add(Position(fwdR, fwdC));
    }

    final bwdR = line.first.row - dr;
    final bwdC = line.first.col - dc;
    if (bwdR >= 0 && bwdR < 15 && bwdC >= 0 && bwdC < 15 &&
        _board.getStone(bwdR, bwdC) == Stone.empty) {
      emptyEnds.add(Position(bwdR, bwdC));
    }

    if (emptyEnds.isEmpty) return null;

    // Return the four with the blocking position
    // If there's only one empty end, that's where the defender must block
    return _FourInfo(
      emptyPos: emptyEnds.first, // Position defender must block
      direction: [dr, dc],
      line: line,
    );
  }

  /// Evaluate a four for move ordering (higher = better)
  double _evaluateFour(_FourInfo four) {
    final pos = four.emptyPos;
    // Prefer moves closer to center
    final centerDist = (pos.row - 7).abs() + (pos.col - 7).abs();
    return 14.0 - centerDist;
  }
}

/// Internal representation of a four pattern
class _FourInfo {
  final Position emptyPos;
  final List<int> direction;
  final List<Position> line;

  const _FourInfo({
    required this.emptyPos,
    required this.direction,
    required this.line,
  });
}
