import 'package:flutter/foundation.dart';
import '../models/board_model.dart';
import '../solver/four_chase_solver.dart';

enum SolverState { idle, running, found, notFound }

class GameProvider extends ChangeNotifier {
  final BoardModel _board = BoardModel();
  Stone _currentPlacement = Stone.black;
  SolverState _solverState = SolverState.idle;
  SolverResult? _solverResult;
  bool _showMoveNumbers = true;
  Set<Position> _highlightedPositions = {};
  List<SolverStep> _solverSteps = [];
  int _highlightedStepIndex = -1;

  // Solver settings
  int _maxDepth = 100;
  Stone _attackerColor = Stone.black;

  BoardModel get board => _board;
  Stone get currentPlacement => _currentPlacement;
  SolverState get solverState => _solverState;
  SolverResult? get solverResult => _solverResult;
  bool get showMoveNumbers => _showMoveNumbers;
  Set<Position> get highlightedPositions => _highlightedPositions;
  List<SolverStep> get solverSteps => _solverSteps;
  int get highlightedStepIndex => _highlightedStepIndex;
  int get maxDepth => _maxDepth;
  Stone get attackerColor => _attackerColor;

  void setCurrentPlacement(Stone stone) {
    _currentPlacement = stone;
    notifyListeners();
  }

  void setAttackerColor(Stone stone) {
    if (stone != Stone.empty) {
      _attackerColor = stone;
      notifyListeners();
    }
  }

  void setMaxDepth(int depth) {
    _maxDepth = depth.clamp(10, 200);
    notifyListeners();
  }

  void toggleMoveNumbers() {
    _showMoveNumbers = !_showMoveNumbers;
    notifyListeners();
  }

  /// Place a stone on the board
  void placeStone(int row, int col) {
    if (_board.canPlace(row, col)) {
      _board.placeStone(row, col, _currentPlacement);
      _clearSolverResult();
      notifyListeners();
    }
  }

  /// Undo last move
  void undo() {
    final pos = _board.undo();
    if (pos != null) {
      _clearSolverResult();
      notifyListeners();
    }
  }

  /// Clear the board
  void clearBoard() {
    _board.clear();
    _clearSolverResult();
    notifyListeners();
  }

  /// Run the four-chase solver
  Future<void> runSolver() async {
    _solverState = SolverState.running;
    _solverResult = null;
    _highlightedPositions = {};
    _solverSteps = [];
    _highlightedStepIndex = -1;
    notifyListeners();

    // Run solver in isolate-like fashion using Future
    await Future.delayed(const Duration(milliseconds: 50));

    final solver = FourChaseSolver(
      board: _board,
      attacker: _attackerColor,
      maxDepth: _maxDepth,
    );

    final result = solver.solve();

    _solverResult = result;
    _solverSteps = result.steps;

    if (result.found) {
      _solverState = SolverState.found;
      // Highlight all attack moves
      _highlightedPositions = result.steps
          .map((s) => s.attackMove)
          .toSet();
      // Also highlight defense moves
      for (final step in result.steps) {
        if (step.defenseMove != null) {
          _highlightedPositions.add(step.defenseMove!);
        }
      }
    } else {
      _solverState = SolverState.notFound;
    }

    notifyListeners();
  }

  /// Highlight a specific step
  void highlightStep(int index) {
    _highlightedStepIndex = index;
    if (index >= 0 && index < _solverSteps.length) {
      _highlightedPositions = {_solverSteps[index].attackMove};
      if (_solverSteps[index].defenseMove != null) {
        _highlightedPositions.add(_solverSteps[index].defenseMove!);
      }
    } else {
      // Show all
      if (_solverResult != null && _solverResult!.found) {
        _highlightedPositions = _solverResult!.steps
            .map((s) => s.attackMove)
            .toSet();
        for (final step in _solverResult!.steps) {
          if (step.defenseMove != null) {
            _highlightedPositions.add(step.defenseMove!);
          }
        }
      }
    }
    notifyListeners();
  }

  void _clearSolverResult() {
    _solverState = SolverState.idle;
    _solverResult = null;
    _highlightedPositions = {};
    _solverSteps = [];
    _highlightedStepIndex = -1;
  }
}
