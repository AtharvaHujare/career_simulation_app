import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'theme.dart';
import 'routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Hive
    await Hive.initFlutter();
    await Hive.openBox('authBox');
    await Hive.openBox('profileBox');
  } catch (e) {
    debugPrint('Hive initialization warning: $e');
  }
  
  runApp(
    const ProviderScope(
      child: CareerSimulationApp(),
    ),
  );
}

class CareerSimulationApp extends StatelessWidget {
  const CareerSimulationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Career Simulation Engine',
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
