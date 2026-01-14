import 'dart:io';

import 'package:best_flutter_ui_templates/app_theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game_list_screen.dart';

/// 游戏社区 Demo 独立入口：
/// 运行方式：
/// flutter run -t game/main_game.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) => runApp(const GameApp()));
}

class GameApp extends StatelessWidget {
  const GameApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness:
            !kIsWeb && Platform.isAndroid ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: AppTheme.nearlyBlack,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    return MaterialApp(
      title: 'Game Community Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppTheme.nearlyBlack,
        scaffoldBackgroundColor: AppTheme.nearlyWhite,
        textTheme: AppTheme.textTheme,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppTheme.nearlyWhite,
          foregroundColor: AppTheme.darkText,
          elevation: 0,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppTheme.darkGrey,
          primary: AppTheme.darkGrey,
          secondary: AppTheme.grey,
          background: AppTheme.nearlyWhite,
        ),
        dividerTheme: const DividerThemeData(color: Color(0xFFE0E0E0)),
        useMaterial3: false,
      ),
      home: const GameListScreen(),
    );
  }
}
