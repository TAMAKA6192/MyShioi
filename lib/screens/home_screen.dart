import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/board_widget.dart';
import '../widgets/control_panel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 800;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.grid_on, size: 22),
            SizedBox(width: 8),
            Text(
              '連珠 四追いソルバー',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, size: 22),
            tooltip: '使い方',
            onPressed: () => _showHelpDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: isWide ? _buildWideLayout(context) : _buildNarrowLayout(context),
      ),
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AspectRatio(
                aspectRatio: 1.0,
                child: BoardWidget(),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: ControlPanel(),
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: AspectRatio(
              aspectRatio: 1.0,
              child: BoardWidget(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: ControlPanel(),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text('使い方', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _HelpSection(
                icon: Icons.touch_app,
                title: '石の配置',
                content: '盤面をタップして石を置きます。\n黒/白の切替はボタンで行います。',
              ),
              SizedBox(height: 12),
              _HelpSection(
                icon: Icons.psychology,
                title: '四追い探索',
                content: '盤面に石を配置した後、「四追い探索開始」\nボタンを押すと、指定した色の四追い勝ちを\n探索します。',
              ),
              SizedBox(height: 12),
              _HelpSection(
                icon: Icons.emoji_events,
                title: '四追い勝ちとは',
                content: '「四」（4つ並んだ状態）を連続して作り、\n相手が防ぎきれない状態にして勝利する\n手筋です。最終的に四々（ダブルフォー）\nまたは五連を達成します。',
              ),
              SizedBox(height: 12),
              _HelpSection(
                icon: Icons.palette,
                title: '結果の見方',
                content: '🔴 オレンジ丸 = 攻め手（四を作る手）\n🟢 緑丸 = 守り手（相手の止め）\n番号は手順を表します。',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('閉じる'),
          ),
        ],
      ),
    );
  }
}

class _HelpSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _HelpSection({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryBlue),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                content,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
