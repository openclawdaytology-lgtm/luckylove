import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _birthDateController = TextEditingController();
  final _birthTimeController = TextEditingController();
  String _gender = 'male';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('정보 입력')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _birthDateController,
              decoration: const InputDecoration(labelText: '생년월일 (YYYY-MM-DD)'),
            ),
            TextField(
              controller: _birthTimeController,
              decoration: const InputDecoration(labelText: '태어난 시간 (HH:MM)'),
            ),
            DropdownButton<String>(
              value: _gender,
              items: const [
                DropdownMenuItem(value: 'male', child: Text('남성')),
                DropdownMenuItem(value: 'female', child: Text('여성')),
              ],
              onChanged: (val) => setState(() => _gender = val!),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (_birthDateController.text.isEmpty || _birthTimeController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('모든 정보를 입력해 주세요! ✨')),
                  );
                  return;
                }
                final user = UserModel(
                  birthDate: _birthDateController.text,
                  birthTime: _birthTimeController.text,
                  gender: _gender,
                );
                await StorageService().saveUser(user);
                widget.onComplete();
              },
              child: const Text('시작하기'),
            ),
          ],
        ),
      ),
    );
  }
}
