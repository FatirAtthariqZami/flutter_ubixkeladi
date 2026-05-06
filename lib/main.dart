import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const KeKong());
}

class KeKong extends StatelessWidget {
  const KeKong({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "KE-KONG",
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: "Roboto",
      ),
      home: const HomePage(),
    );
  }
}