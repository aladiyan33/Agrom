import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'api/agromind_api.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<AgroMindApi>(
          create: (_) => AgroMindApi(baseUrl: 'http://10.0.2.2:8000'), // Use 10.0.2.2 for Android emulator to access host machine's localhost
        ),
      ],
      child: const AgroMindAIApp(),
    ),
  );
}

class AgroMindAIApp extends StatelessWidget {
  const AgroMindAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroMind AI',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
