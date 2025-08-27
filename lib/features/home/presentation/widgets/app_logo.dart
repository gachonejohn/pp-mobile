import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/PetroPal_logo.png',
      height: 32,
      fit: BoxFit.contain,
    );
  }
}