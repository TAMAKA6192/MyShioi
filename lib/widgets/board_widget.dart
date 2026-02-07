import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/board_model.dart';
import '../models/game_provider.dart';
import '../theme/app_theme.dart';
import '../solver/four_chase_solver.dart';
import 'package:provider/provider.dart';

class BoardWidget extends StatelessWidget {
  const BoardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final boardSize = math.min(constraints.maxWidth, constraints.maxHeight);
            final cellSize = boardSize / 16;
            final stoneRadius = cellSize * 0.42;

            return GestureDetector(
              onTapUp: (details) {
                if (game.solverState == SolverState.running) return;
                final localPos = details.localPosition;
                final col = ((localPos.dx - cellSize * 0.5) / cellSize).round();
                final row = ((localPos.dy - cellSize * 0.5) / cellSize).round();
                if (row >= 0 && row < 15 && col >= 0 && col < 15) {
                  game.placeStone(row, col);
                }
              },
              child: CustomPaint(
                size: Size(boardSize, boardSize),
                painter: _BoardPainter(
                  board: game.board,
                  cellSize: cellSize,
                  stoneRadius: stoneRadius,
                  showMoveNumbers: game.showMoveNumbers,
                  highlightedPositions: game.highlightedPositions,
                  solverSteps: game.solverSteps,
                  solverFound: game.solverState == SolverState.found,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _BoardPainter extends CustomPainter {
  final BoardModel board;
  final double cellSize;
  final double stoneRadius;
  final bool showMoveNumbers;
  final Set<Position> highlightedPositions;
  final List<SolverStep> solverSteps;
  final bool solverFound;

  _BoardPainter({
    required this.board,
    required this.cellSize,
    required this.stoneRadius,
    required this.showMoveNumbers,
    required this.highlightedPositions,
    required this.solverSteps,
    required this.solverFound,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawBoard(canvas, size);
    _drawStarPoints(canvas);
    _drawCoordinates(canvas);
    _drawStones(canvas);
    if (solverFound) {
      _drawSolverPath(canvas);
    }
    _drawLastMoveMarker(canvas);
  }

  void _drawBoard(Canvas canvas, Size size) {
    // Background
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppTheme.boardColor,
          AppTheme.boardColor.withValues(alpha: 0.85),
          const Color(0xFFD4A540),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(4),
      ),
      bgPaint,
    );

    // Grid lines
    final gridPaint = Paint()
      ..color = AppTheme.gridColor.withValues(alpha: 0.7)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final offset = cellSize * 0.5;
    for (int i = 0; i < 15; i++) {
      final pos = offset + i * cellSize;
      // Horizontal
      canvas.drawLine(
        Offset(offset, pos),
        Offset(offset + 14 * cellSize, pos),
        gridPaint,
      );
      // Vertical
      canvas.drawLine(
        Offset(pos, offset),
        Offset(pos, offset + 14 * cellSize),
        gridPaint,
      );
    }

    // Border
    final borderPaint = Paint()
      ..color = AppTheme.gridColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawRect(
      Rect.fromLTWH(
        offset, offset,
        14 * cellSize, 14 * cellSize,
      ),
      borderPaint,
    );
  }

  void _drawStarPoints(Canvas canvas) {
    final starPaint = Paint()
      ..color = AppTheme.gridColor
      ..style = PaintingStyle.fill;

    const starPoints = [
      [3, 3], [3, 7], [3, 11],
      [7, 3], [7, 7], [7, 11],
      [11, 3], [11, 7], [11, 11],
    ];

    final offset = cellSize * 0.5;
    for (final sp in starPoints) {
      canvas.drawCircle(
        Offset(offset + sp[1] * cellSize, offset + sp[0] * cellSize),
        cellSize * 0.1,
        starPaint,
      );
    }
  }

  void _drawCoordinates(Canvas canvas) {
    final offset = cellSize * 0.5;
    for (int i = 0; i < 15; i++) {
      // Column labels (A-O)
      final colLabel = String.fromCharCode('A'.codeUnitAt(0) + i);
      _drawText(
        canvas,
        colLabel,
        Offset(offset + i * cellSize, offset + 14.6 * cellSize),
        fontSize: cellSize * 0.28,
        color: AppTheme.gridColor.withValues(alpha: 0.6),
      );

      // Row labels (15-1)
      _drawText(
        canvas,
        '${15 - i}',
        Offset(offset - cellSize * 0.45, offset + i * cellSize),
        fontSize: cellSize * 0.28,
        color: AppTheme.gridColor.withValues(alpha: 0.6),
      );
    }
  }

  void _drawStones(Canvas canvas) {
    final offset = cellSize * 0.5;
    final history = board.moveHistory;

    for (int r = 0; r < 15; r++) {
      for (int c = 0; c < 15; c++) {
        final stone = board.getStone(r, c);
        if (stone == Stone.empty) continue;

        final center = Offset(offset + c * cellSize, offset + r * cellSize);
        _drawStone(canvas, center, stone);

        // Draw move number
        if (showMoveNumbers) {
          final pos = Position(r, c);
          final moveIndex = history.indexOf(pos);
          if (moveIndex >= 0) {
            _drawText(
              canvas,
              '${moveIndex + 1}',
              center,
              fontSize: stoneRadius * 0.85,
              color: stone == Stone.black ? Colors.white : Colors.black,
              bold: true,
            );
          }
        }
      }
    }
  }

  void _drawStone(Canvas canvas, Offset center, Stone stone) {
    if (stone == Stone.black) {
      // Black stone with gradient
      final gradient = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [
          const Color(0xFF555555),
          AppTheme.blackStone,
        ],
      );
      final paint = Paint()
        ..shader = gradient.createShader(
          Rect.fromCircle(center: center, radius: stoneRadius),
        );
      // Shadow
      canvas.drawCircle(
        center + const Offset(1.5, 1.5),
        stoneRadius,
        Paint()..color = Colors.black.withValues(alpha: 0.3),
      );
      canvas.drawCircle(center, stoneRadius, paint);
    } else {
      // White stone with gradient
      final gradient = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [
          Colors.white,
          AppTheme.whiteStone,
        ],
      );
      final paint = Paint()
        ..shader = gradient.createShader(
          Rect.fromCircle(center: center, radius: stoneRadius),
        );
      // Shadow
      canvas.drawCircle(
        center + const Offset(1.5, 1.5),
        stoneRadius,
        Paint()..color = Colors.black.withValues(alpha: 0.2),
      );
      canvas.drawCircle(center, stoneRadius, paint);
      // Border
      canvas.drawCircle(
        center,
        stoneRadius,
        Paint()
          ..color = AppTheme.whiteStoneStroke.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
    }
  }

  void _drawSolverPath(Canvas canvas) {
    if (solverSteps.isEmpty) return;

    final offset = cellSize * 0.5;
    int moveNum = 1;

    for (int i = 0; i < solverSteps.length; i++) {
      final step = solverSteps[i];
      final attackCenter = Offset(
        offset + step.attackMove.col * cellSize,
        offset + step.attackMove.row * cellSize,
      );

      // Check if this position already has a stone on the board
      final existingStone = board.getStoneAt(step.attackMove);
      if (existingStone == Stone.empty) {
        // Draw ghost attack stone
        _drawGhostStone(canvas, attackCenter, true, moveNum);
      } else {
        // Draw highlight ring on existing stone
        _drawHighlightRing(canvas, attackCenter, AppTheme.attackHighlight);
      }
      moveNum++;

      if (step.defenseMove != null) {
        final defenseCenter = Offset(
          offset + step.defenseMove!.col * cellSize,
          offset + step.defenseMove!.row * cellSize,
        );
        final existingDefStone = board.getStoneAt(step.defenseMove!);
        if (existingDefStone == Stone.empty) {
          _drawGhostStone(canvas, defenseCenter, false, moveNum);
        } else {
          _drawHighlightRing(canvas, defenseCenter, AppTheme.defenseHighlight);
        }
        moveNum++;
      }
    }

    // Draw arrows connecting the sequence
    if (solverSteps.length > 1) {
      _drawSequenceArrows(canvas);
    }
  }

  void _drawGhostStone(Canvas canvas, Offset center, bool isAttack, int num) {
    final color = isAttack ? AppTheme.attackHighlight : AppTheme.defenseHighlight;

    // Semi-transparent stone
    canvas.drawCircle(
      center,
      stoneRadius * 0.9,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..style = PaintingStyle.fill,
    );

    // Border
    canvas.drawCircle(
      center,
      stoneRadius * 0.9,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Number
    _drawText(
      canvas,
      '$num',
      center,
      fontSize: stoneRadius * 0.8,
      color: color,
      bold: true,
    );
  }

  void _drawHighlightRing(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(
      center,
      stoneRadius + 2,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
  }

  void _drawSequenceArrows(Canvas canvas) {
    final offset = cellSize * 0.5;
    final arrowPaint = Paint()
      ..color = AppTheme.attackHighlight.withValues(alpha: 0.4)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < solverSteps.length - 1; i++) {
      final step = solverSteps[i];
      Position fromPos;
      if (step.defenseMove != null) {
        fromPos = step.defenseMove!;
      } else {
        fromPos = step.attackMove;
      }
      final toPos = solverSteps[i + 1].attackMove;

      final from = Offset(
        offset + fromPos.col * cellSize,
        offset + fromPos.row * cellSize,
      );
      final to = Offset(
        offset + toPos.col * cellSize,
        offset + toPos.row * cellSize,
      );

      // Draw dashed line
      final path = Path()..moveTo(from.dx, from.dy);
      path.lineTo(to.dx, to.dy);
      canvas.drawPath(path, arrowPaint);
    }
  }

  void _drawLastMoveMarker(Canvas canvas) {
    final history = board.moveHistory;
    if (history.isEmpty || solverFound) return;

    final lastPos = history.last;
    final offset = cellSize * 0.5;
    final center = Offset(
      offset + lastPos.col * cellSize,
      offset + lastPos.row * cellSize,
    );

    final stone = board.getStoneAt(lastPos);
    final markerColor = stone == Stone.black
        ? AppTheme.lastMoveHighlight
        : AppTheme.attackHighlight;

    canvas.drawCircle(
      center,
      stoneRadius * 0.3,
      Paint()
        ..color = markerColor
        ..style = PaintingStyle.fill,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    double fontSize = 12,
    Color color = Colors.black,
    bool bold = false,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) => true;
}
