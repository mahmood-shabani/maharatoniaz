import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'features/home/home_screen.dart';
import 'features/web/web_home_screen.dart';

class MaharatoniazApp extends StatelessWidget {
  const MaharatoniazApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مهارت و نیاز',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: LayoutBuilder(
        builder: (context, constraints) {
          // A desktop browser gets a dedicated marketplace layout. The
          // installed app and narrow mobile-browser layout keep the mobile UI.
          if (kIsWeb && constraints.maxWidth >= 900) {
            return const WebHomeScreen();
          }
          return const Directionality(
            textDirection: TextDirection.rtl,
            child: HomeScreen(),
          );
        },
      ),
    );
  }
}
