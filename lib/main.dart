import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'models/game_state.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const DeckDefenseApp());
}

class DeckDefenseApp extends StatelessWidget {
  const DeckDefenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameState(),
      child: MaterialApp(
        title: 'Deck Defense',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.dark(
            primary: const Color(0xFF4CAF93),
            secondary: const Color(0xFFFFD700),
            surface: const Color(0xFF1A1A2E),
          ),
          scaffoldBackgroundColor: const Color(0xFF1A1A2E),
          fontFamily: 'Galmuri9',
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
