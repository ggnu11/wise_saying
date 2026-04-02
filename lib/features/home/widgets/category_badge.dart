import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoryBadge extends StatelessWidget {
  final String category;

  const CategoryBadge({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F0EB),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        category,
        style: GoogleFonts.notoSansKr(
          fontSize: 10,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF8C8880),
        ),
      ),
    );
  }
}
