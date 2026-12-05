import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/app_flow.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF07080B),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  runApp(UchihaNightApp(prefs: prefs));
}

class UchihaNightApp extends StatelessWidget {
  const UchihaNightApp({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Uchiha Night',
      debugShowCheckedModeBanner: false,
      theme: buildNightTheme(),
      home: AppFlow(prefs: prefs),
    );
  }
}
