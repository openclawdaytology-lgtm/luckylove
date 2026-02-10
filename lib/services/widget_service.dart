import 'package:home_widget/home_widget.dart';

class WidgetService {
  static const String _groupId = 'group.luckylove'; // iOS App Group ID
  static const String _androidWidgetName = 'RomanceWeatherWidget';

  Future<void> updateWidget(String weather, String description) async {
    await HomeWidget.saveWidgetData<String>('weather', weather);
    await HomeWidget.saveWidgetData<String>('description', description);
    await HomeWidget.updateWidget(
      name: _androidWidgetName,
      iOSName: 'RomanceWeatherWidget',
    );
  }
}
