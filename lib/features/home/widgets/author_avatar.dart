import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AuthorAvatar extends StatelessWidget {
  final String author;

  const AuthorAvatar({super.key, required this.author});

  @override
  Widget build(BuildContext context) {
    final initials = author.length >= 2 ? author.substring(0, 2) : author;

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFF0EDE8),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFE8E4DE),
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: GoogleFonts.notoSansKr(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF6B6762),
        ),
      ),
    );
  }
}
