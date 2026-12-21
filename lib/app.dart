import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'features/home/home_screen.dart';

class MaharatoniazApp extends StatelessWidget {
  const MaharatoniazApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مهارت و نیاز',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}
