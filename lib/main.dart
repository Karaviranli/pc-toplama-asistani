import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/build_state.dart';
import 'screens/home_screen.dart';
import 'services/ad_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AdService.initialize(); // AdMob Başlat
  AdService.loadInterstitial(); // Reklamı Önden Yükle
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BuildState()),
      ],
      child: const TechBuildApp(),
    ),
  );
}

class TechBuildApp extends StatelessWidget {
  const TechBuildApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF1E1E1E)),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<BuildState>(context, listen: false).loadHardwareData().then((_) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.tealAccent)));
  }
}