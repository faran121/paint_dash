import 'package:flutter/material.dart';

class BannerAdWidget extends StatelessWidget {
  const BannerAdWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      color: const Color(0xFF1A1A2E),
      child: const Center(
        child: Text(
          'Ad Placeholder',
          style: TextStyle(color: Color(0xFF555577), fontSize: 12),
        ),
      ),
    );
  }
}
