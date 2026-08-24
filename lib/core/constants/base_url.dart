import 'package:shared_preferences/shared_preferences.dart';

Future<String> getBaseUrl() async {

  final prefs = await SharedPreferences.getInstance();

  return prefs.getString('base_url') ?? 'https://app.rixbo.com';

}