import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/models/quote.dart';
import 'author_avatar.dart';
import 'category_badge.dart';

class QuoteCard extends StatelessWidget {
  final Quote quote;
  final double opacity;
  final double slideOffset;

  const QuoteCard({
    super.key,
    required this.quote,
    this.opacity = 1.0,
    this.slideOffset = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(slideOffset, 0),
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: const Color(0xFFF0EDE8),
              width: 1,
            ),
            boxShadow: [
              // Diffuse ambient shadow
              BoxShadow(
                color: const Color(0xFF2C2A26).withValues(alpha: 0.07),
                blurRadius: 40,
                spreadRadius: 0,
                offset: const Offset(0, 12),
              ),
              // Key shadow — gives the card its lift
              BoxShadow(
                color: const Color(0xFF2C2A26).withValues(alpha: 0.09),
                blurRadius: 16,
                spreadRadius: -4,
                offset: const Offset(0, 6),
              ),
              // Contact shadow — anchors the card to the surface
              BoxShadow(
                color: const Color(0xFF2C2A26).withValues(alpha: 0.05),
                blurRadius: 4,
                spreadRadius: 0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              CategoryBadge(category: quote.category),
              const SizedBox(height: 20),
              Text(
                '\u201C',
                style: GoogleFonts.notoSerif(
                  fontSize: 48,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFD4C9B8),
                  height: 0.9,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                quote.text,
                style: GoogleFonts.notoSansKr(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF2C2A26),
                  height: 1.8,
                  letterSpacing: -0.1,
                ),
                softWrap: true,
              ),
              const SizedBox(height: 24),
              _Divider(),
              const SizedBox(height: 20),
              Row(
                children: [
                  AuthorAvatar(author: quote.author),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quote.author,
                          style: GoogleFonts.notoSansKr(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2C2A26),
                            letterSpacing: -0.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (quote.authorRole.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            quote.authorRole,
                            style: GoogleFonts.notoSansKr(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFFAEABA4),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 2,
          decoration: BoxDecoration(
            color: const Color(0xFF2C2A26),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 1,
            color: const Color(0xFFF0EDE8),
          ),
        ),
      ],
    );
  }
}
