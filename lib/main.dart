import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'providers/wallet_provider.dart';
import 'screens/splash_screen.dart';
import 'services/storage_service.dart';
import 'services/wallet_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Load saved data before the app starts
  final storage = StorageService();
  await storage.init();

  final wallet = WalletProvider(WalletService(storage));
  await wallet.init(); // creates the demo account on first launch

  runApp(
    ChangeNotifierProvider<WalletProvider>.value(
      value: wallet,
      child: const PocketPayApp(),
    ),
  );
}

class PocketPayApp extends StatelessWidget {
  const PocketPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPay',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}