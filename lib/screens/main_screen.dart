import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/fortune_model.dart';
import '../models/user_model.dart';
import '../services/ai_service.dart';

import '../services/widget_service.dart';

class MainScreen extends StatefulWidget {
  final UserModel user;
  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late Future<FortuneModel> _fortuneFuture;
  final String _openAIKey = 'YOUR_OPENAI_API_KEY'; // 사용자가 직접 채워야 함

  @override
  void initState() {
    super.initState();
    _loadFortune();
  }

  void _loadFortune() {
    setState(() {
      _fortuneFuture = AIService(apiKey: _openAIKey).getDailyFortune(widget.user);
    });
    
    // 위젯 업데이트 (데이터 로드 완료 후 실행되도록 Future 체이닝)
    _fortuneFuture.then((fortune) {
      WidgetService().updateWidget(fortune.weather, fortune.description);
    }).catchError((e) {
      debugPrint('Widget Update Error: $e');
    });
  }

  Future<void> _launchCoupang(String query) async {
    final url = Uri.parse('https://www.coupang.com/nm/search?q=$query');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  IconData _getWeatherIcon(String weather) {
    switch (weather.toLowerCase()) {
      case 'sunny': return Icons.wb_sunny_rounded;
      case 'cloudy': return Icons.wb_cloudy_rounded;
      case 'rainy': return Icons.umbrella_rounded;
      case 'stormy': return Icons.thunderstorm_rounded;
      default: return Icons.wb_sunny_rounded;
    }
  }

  Color _getWeatherColor(String weather) {
    switch (weather.toLowerCase()) {
      case 'sunny': return Colors.orangeAccent;
      case 'cloudy': return Colors.blueGrey;
      case 'rainy': return Colors.blueAccent;
      case 'stormy': return Colors.deepPurpleAccent;
      default: return Colors.pinkAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘의 연애날씨'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadFortune,
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
        future: _fortuneFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('에러가 발생했어요! 😥\nAPI 키를 확인해 주세요.'));
          }

          final fortune = snapshot.data!;
          final weatherColor = _getWeatherColor(fortune.weather);

          return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [weatherColor.withOpacity(0.3), Colors.white],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const Text('오늘의 연애날씨', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Icon(_getWeatherIcon(fortune.weather), size: 100, color: weatherColor),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Text(
                      fortune.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, height: 1.5),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.pink.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Text('💕 오늘의 행운템', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () => _launchCoupang(fortune.luckyItem),
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: Text('${fortune.luckyItem} 보러가기'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pinkAccent,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "이 포스팅은 쿠팡 파트너스 활동의 일환으로,\n이에 따른 일정액의 수수료를 제공받습니다.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
