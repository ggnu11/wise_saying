import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FilterIndicator extends StatelessWidget {
  final String category;
  final VoidCallback onClear;

  const FilterIndicator({
    super.key,
    required this.category,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '필터: $category',
          style: GoogleFonts.notoSansKr(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF8C8880),
          ),
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: onClear,
          behavior: HitTestBehavior.opaque,
          child: const Padding(
            padding: EdgeInsets.all(2),
            child: Icon(
              Icons.close_rounded,
              size: 13,
              color: Color(0xFF8C8880),
            ),
          ),
        ),
      ],
    );
  }
}
