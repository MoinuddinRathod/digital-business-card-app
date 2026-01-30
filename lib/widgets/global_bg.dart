import 'package:flutter/material.dart';

class GlobalBg extends StatelessWidget {
  const GlobalBg({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            transform: GradientRotation(135),
            colors: [
              Color(0xFFB6DF9D).withValues(alpha: 0.1),
              Colors.white,
              Color(0xFFB6DF9D).withValues(alpha: 0.1),
            ],
          ),
        ),
      ),
    );
  }
}
