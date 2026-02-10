class FortuneModel {
  final String weather;      // sunny, cloudy, rainy, etc.
  final String description;  // 운세 설명
  final String luckyItem;    // 행운템 키워드 (쿠팡 검색용)

  FortuneModel({
    required this.weather,
    required this.description,
    required this.luckyItem,
  });

  factory FortuneModel.fromJson(Map<String, dynamic> json) => FortuneModel(
    weather: json['weather'] ?? 'sunny',
    description: json['description'] ?? '',
    luckyItem: json['lucky_item'] ?? '',
  );
}
