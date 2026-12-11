import 'package:flutter/material.dart';
import 'screens/home_shell.dart';
import 'services/app_state.dart';
import 'services/bible_repository.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = BibleRepository();
  final appState = AppState(repository);
  await appState.init();
  runApp(ParolaApp(state: appState));
}

class ParolaApp extends StatelessWidget {
  final AppState state;

  const ParolaApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return MaterialApp(
          title: 'Bíblia · Bibbia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(state.themeMode),
          home: HomeShell(state: state),
        );
      },
    );
  }
}
