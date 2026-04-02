import 'package:flutter/material.dart';

class ProgressBar extends StatelessWidget {
  final int total;
  final int current;

  const ProgressBar({
    super.key,
    required this.total,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (index) {
        Color color;
        double width;

        if (index < current) {
          color = const Color(0xFFC2BFB9);
          width = 1.0;
        } else if (index == current) {
          color = const Color(0xFF2C2A26);
          width = 1.5;
        } else {
          color = const Color(0xFFEDE9E2);
          width = 1.0;
        }

        final isLast = index == total - 1;

        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: EdgeInsets.only(right: isLast ? 0 : 3),
            height: width,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
