import 'package:flutter/material.dart';
import '../../../core/models/quote.dart';
import 'quote_card.dart';

class CardStack extends StatefulWidget {
  final Quote quote;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const CardStack({
    super.key,
    required this.quote,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  State<CardStack> createState() => _CardStackState();
}

class _CardStackState extends State<CardStack>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnim;
  late Animation<double> _slideAnim;

  bool _isAnimating = false;
  bool _goingForward = true;
  late Quote _displayedQuote;

  @override
  void initState() {
    super.initState();
    _displayedQuote = widget.quote;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    _opacityAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideAnim = Tween<double>(begin: 0.0, end: -24.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (_goingForward) {
          widget.onNext();
        } else {
          widget.onPrevious();
        }
        _controller.reset();
        _isAnimating = false;
      }
    });
  }

  @override
  void didUpdateWidget(CardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quote != oldWidget.quote) {
      setState(() {
        _displayedQuote = widget.quote;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _triggerNext() {
    if (_isAnimating) return;
    _isAnimating = true;
    _goingForward = true;
    _controller.forward();
  }

  void _triggerPrevious() {
    if (_isAnimating) return;
    _isAnimating = true;
    _goingForward = false;
    _controller.forward();
  }

  double _dragStart = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragStart: (d) => _dragStart = d.localPosition.dx,
      onHorizontalDragEnd: (d) {
        final delta = d.localPosition.dx - _dragStart;
        if (delta < -40) {
          _triggerNext();
        } else if (delta > 40) {
          _triggerPrevious();
        }
      },
      child: Padding(
        // Bottom padding gives room for the back cards to peek out
        padding: const EdgeInsets.only(bottom: 14),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Back card (furthest) — peeks 12px below, inset 10px each side
            Positioned.fill(
              top: 14,
              left: 10,
              right: 10,
              bottom: -14,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9E2),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2C2A26).withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            // Middle card — peeks 7px below, inset 5px each side
            Positioned.fill(
              top: 7,
              left: 5,
              right: 5,
              bottom: -7,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F2ED),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2C2A26).withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            // Front card — non-positioned, sets the Stack height
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return QuoteCard(
                  quote: _displayedQuote,
                  opacity: _opacityAnim.value,
                  slideOffset: _goingForward
                      ? _slideAnim.value
                      : -_slideAnim.value,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
