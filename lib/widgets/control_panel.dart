import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/board_model.dart';
import '../models/game_provider.dart';
import '../theme/app_theme.dart';

class ControlPanel extends StatelessWidget {
  const ControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, child) {
        return Column(
          children: [
            _buildStoneSelector(context, game),
            const SizedBox(height: 8),
            _buildActionButtons(context, game),
            const SizedBox(height: 8),
            _buildSolverSection(context, game),
          ],
        );
      },
    );
  }

  Widget _buildStoneSelector(BuildContext context, GameProvider game) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            const Text('配置:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(width: 8),
            _stoneButton(context, game, Stone.black, '黒'),
            const SizedBox(width: 6),
            _stoneButton(context, game, Stone.white, '白'),
            const Spacer(),
            IconButton(
              icon: Icon(
                game.showMoveNumbers ? Icons.format_list_numbered : Icons.format_list_numbered_rtl,
                size: 20,
              ),
              tooltip: '手数表示',
              onPressed: game.toggleMoveNumbers,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
            Text(
              '${game.board.moveCount}手',
              style: TextStyle(
                color: AppTheme.primaryBlue.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stoneButton(
    BuildContext context, GameProvider game, Stone stone, String label,
  ) {
    final isSelected = game.currentPlacement == stone;
    return GestureDetector(
      onTap: () => game.setCurrentPlacement(stone),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.primaryBlue : Colors.grey.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: stone == Stone.black ? AppTheme.blackStone : AppTheme.whiteStone,
                border: stone == Stone.white
                    ? Border.all(color: Colors.grey, width: 0.5)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, GameProvider game) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: game.board.moveCount > 0 ? game.undo : null,
            icon: const Icon(Icons.undo, size: 18),
            label: const Text('戻す', style: TextStyle(fontSize: 12)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: game.board.moveCount > 0 ? game.clearBoard : null,
            icon: const Icon(Icons.clear_all, size: 18),
            label: const Text('クリア', style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }

  Widget _buildSolverSection(BuildContext context, GameProvider game) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, size: 20, color: AppTheme.primaryBlue),
                const SizedBox(width: 6),
                const Text(
                  '四追いソルバー',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const Spacer(),
                _attackerSelector(game),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 42,
              child: ElevatedButton.icon(
                onPressed: game.solverState == SolverState.running
                    ? null
                    : () => game.runSolver(),
                icon: game.solverState == SolverState.running
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.play_arrow, size: 20),
                label: Text(
                  game.solverState == SolverState.running ? '探索中...' : '四追い探索開始',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.attackHighlight,
                ),
              ),
            ),
            if (game.solverResult != null) ...[
              const SizedBox(height: 10),
              _buildResultCard(context, game),
            ],
          ],
        ),
      ),
    );
  }

  Widget _attackerSelector(GameProvider game) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('攻め:', style: TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: () => game.setAttackerColor(Stone.black),
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.blackStone,
              border: game.attackerColor == Stone.black
                  ? Border.all(color: AppTheme.attackHighlight, width: 2)
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: () => game.setAttackerColor(Stone.white),
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.whiteStone,
              border: Border.all(
                color: game.attackerColor == Stone.white
                    ? AppTheme.attackHighlight
                    : Colors.grey,
                width: game.attackerColor == Stone.white ? 2 : 0.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(BuildContext context, GameProvider game) {
    final result = game.solverResult!;
    final isFound = result.found;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isFound
            ? AppTheme.attackHighlight.withValues(alpha: 0.08)
            : Colors.grey.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isFound
              ? AppTheme.attackHighlight.withValues(alpha: 0.3)
              : Colors.grey.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isFound ? Icons.emoji_events : Icons.search_off,
                color: isFound ? AppTheme.attackHighlight : Colors.grey,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  result.message,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isFound ? AppTheme.attackHighlight : Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),
          if (isFound && result.steps.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 6),
            const Text(
              '手順:',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 4),
            ...result.steps.asMap().entries.map((entry) {
              final idx = entry.key;
              final step = entry.value;
              final isHighlighted = game.highlightedStepIndex == idx;
              return GestureDetector(
                onTap: () => game.highlightStep(
                    isHighlighted ? -1 : idx),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? AppTheme.accentBlue.withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${idx + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          step.description,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => game.highlightStep(-1),
              child: const Text('全体表示', style: TextStyle(fontSize: 11)),
            ),
          ],
          Text(
            '探索ノード: ${result.nodesSearched}',
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
