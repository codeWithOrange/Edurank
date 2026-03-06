import 'package:edurank/core/database/objectbox.dart';
import 'package:edurank/core/theme/app_theme.dart';
import 'package:edurank/features/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

late ObjectBox objectBox;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  objectBox = await ObjectBox.create();

  runApp(const ProviderScope(child: EduRank()));
}

class EduRank extends StatelessWidget {
  const EduRank({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "EduRank",
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      home: const HomeScreen(),

      /// Apple-like smooth scrolling physics
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        physics: const BouncingScrollPhysics(),
      ),
    );
  }
}
