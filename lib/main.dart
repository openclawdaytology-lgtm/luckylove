import 'package:flutter/material.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_screen.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'services/payment_service.dart';
import 'models/user_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Phase 4 Services Initialization
  await NotificationService().init();
  await PaymentService().init();
  
  runApp(const RomanceWeatherApp());
}

class RomanceWeatherApp extends StatelessWidget {
  const RomanceWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Romance Weather',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
      ),
      home: const Initializer(),
    );
  }
}

class Initializer extends StatefulWidget {
  const Initializer({super.key});

  @override
  State<Initializer> createState() => _InitializerState();
}

class _InitializerState extends State<Initializer> {
  bool _isLoading = true;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _checkUser();
  }

  Future<void> _checkUser() async {
    final user = await StorageService().getUser();
    
    // 매일 아침 8시 알림 예약 (Phase 4)
    if (user != null) {
      await NotificationService().scheduleDailyFortune(8, 0);
    }

    setState(() {
      _user = user;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    
    if (_user == null) {
      return OnboardingScreen(onComplete: _checkUser);
    }
    
    return MainScreen(user: _user!);
  }
}
