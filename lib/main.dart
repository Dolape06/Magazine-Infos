import 'package:flutter/material.dart';
import 'views/redacteur_interface.dart';

void main() {
  runApp(const MonApplication());
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Magazine Infos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB71C6E)),
        useMaterial3: true,
      ),
      home: const RedacteurInterface(),
      debugShowCheckedModeBanner: false,
    );
  }
}
