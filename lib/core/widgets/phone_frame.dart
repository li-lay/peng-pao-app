import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({required this.child, super.key});

  static const double phoneWidth = 430;
  static const double phoneHeight = 932;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;

    final viewport = MediaQuery.sizeOf(context);
    final height = math.min(phoneHeight, viewport.height - 48).clamp(
      0.0,
      phoneHeight,
    );

    return ColoredBox(
      color: const Color(0xFF0E0E10),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: phoneWidth,
            height: height,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(44),
                border: Border.all(color: Colors.black, width: 12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 40,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
