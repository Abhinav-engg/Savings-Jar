import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/ask_name.dart';
import 'screens/home_screens.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final String? savedName = prefs.getString('userName');

  runApp(MyApp(savedName: savedName));
}

class MyApp extends StatelessWidget {
  final String? savedName;

  const MyApp({super.key, this.savedName});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Savings Jarr',
      theme: ThemeData(
        primaryColor: AppColors.primaryColor,
        scaffoldBackgroundColor: AppColors.secondaryColor,
      ),

      home: (savedName == null || savedName!.isEmpty) ? const AskName() : HomeScreen(userName: savedName!),
    );
  }
}