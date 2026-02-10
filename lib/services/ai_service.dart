import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/fortune_model.dart';
import '../models/user_model.dart';

class AIService {
  final String apiKey; // OpenAI API Key

  AIService({required this.apiKey});

  Future<FortuneModel> getDailyFortune(UserModel user) async {
    const url = 'https://api.openai.com/v1/chat/completions';
    
    final prompt = "나의 생년월일은 ${user.birthDate}이고 태어난 시간은 ${user.birthTime}, 성별은 ${user.gender}야. "
                   "오늘의 연애운을 분석해줘. "
                   "결과는 반드시 JSON 형식으로 줘: "
                   "{ \"weather\": \"sunny/cloudy/rainy/stormy 중 하나\", \"description\": \"친근한 말투의 운세 설명\", \"lucky_item\": \"행운의 아이템 키워드 1개\" }";

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'gpt-4o',
        'messages': [
          {'role': 'system', 'content': '너는 전문 명리학자이자 연애 코치야.'},
          {'role': 'user', 'content': prompt}
        ],
        'response_format': { 'type': 'json_object' }
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final content = data['choices'][0]['message']['content'];
      return FortuneModel.fromJson(jsonDecode(content));
    } else {
      throw Exception('AI 응답을 가져오는데 실패했습니다.');
    }
  }
}
