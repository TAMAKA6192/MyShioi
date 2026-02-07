import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/game_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RenjuSolverApp());
}

class RenjuSolverApp extends StatelessWidget {
  const RenjuSolverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameProvider(),
      child: MaterialApp(
        title: '連珠 四追いソルバー',
        theme: AppTheme.theme,
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
