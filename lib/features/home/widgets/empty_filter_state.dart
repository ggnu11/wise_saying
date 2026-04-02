import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EmptyFilterState extends StatelessWidget {
  const EmptyFilterState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 40,
            color: Color(0xFFC2BFB9),
          ),
          const SizedBox(height: 16),
          Text(
            '해당 카테고리의 명언이 없습니다.',
            style: GoogleFonts.notoSansKr(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFAEABA4),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '다른 카테고리를 선택해보세요.',
            style: GoogleFonts.notoSansKr(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFC2BFB9),
            ),
          ),
        ],
      ),
    );
  }
}
