import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YUSAGYM',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: Scaffold(
        body: Center(
          child: Text('YUSAGYM', style: Theme.of(context).textTheme.displayLarge),
        ),
      ),
    );
  }
}