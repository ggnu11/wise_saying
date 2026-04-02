import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/providers/quote_provider.dart';
import '../../core/utils/fortune.dart';
import 'widgets/card_stack.dart';
import 'widgets/progress_bar.dart';
import 'widgets/nav_row.dart';
import 'widgets/filter_button.dart';
import 'widgets/filter_indicator.dart';
import 'widgets/empty_filter_state.dart';
import 'widgets/category_bottom_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _showFortune = false;
  final String _fortune = Fortune.getTodayFortune();

  void _openCategorySheet(QuoteState state, QuoteNotifier notifier) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CategoryBottomSheet(
        categories: state.availableCategories,
        selectedCategory: state.selectedCategory,
        onSelect: notifier.selectCategory,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(quoteProvider);
    final notifier = ref.read(quoteProvider.notifier);
    final today = DateFormat('yyyy.MM.dd').format(DateTime.now());

    if (state.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF0EDE8),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF2C2A26),
            strokeWidth: 2,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF0EDE8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE5E1DA),
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark,
        ),
        titleSpacing: 20,
        title: Text(
          '오늘의 명언',
          style: GoogleFonts.notoSansKr(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1814),
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Center(
              child: Text(
                today,
                style: GoogleFonts.notoSansKr(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF8C8880),
                ),
              ),
            ),
          ),
          FilterButton(
            isActive: state.selectedCategory != null,
            onTap: () => _openCategorySheet(state, notifier),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFE8E5DF),
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/data/background.jpg',
            fit: BoxFit.cover,
          ),
          Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            if (state.selectedCategory != null) ...[
              FilterIndicator(
                category: state.selectedCategory!,
                onClear: () => notifier.selectCategory(null),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              '매일 새로운 영감을 만나보세요',
              style: GoogleFonts.notoSansKr(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: const Color(0xFFC2BFB9),
              ),
            ),
            const SizedBox(height: 20),
            if (state.filteredQuotes.isEmpty)
              const Expanded(child: EmptyFilterState())
            else ...[
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CardStack(
                          key: ValueKey(state.currentIndex),
                          quote: state.currentQuote!,
                          onNext: notifier.next,
                          onPrevious: notifier.previous,
                        ),
                        const SizedBox(height: 24),
                        _buildFortuneSection(),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ProgressBar(
                total: state.filteredQuotes.length,
                current: state.currentIndex,
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  '← 스와이프하거나 버튼으로 →',
                  style: GoogleFonts.notoSansKr(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFC2BFB9),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              NavRow(
                onPrevious: notifier.previous,
                onNext: notifier.next,
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  '${state.currentIndex + 1} / ${state.filteredQuotes.length}',
                  style: GoogleFonts.notoSansKr(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFC2BFB9),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ],
        ),
          ),
        ],
      ),
    );
  }

  Widget _buildFortuneSection() {
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _showFortune = !_showFortune),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: _showFortune
                  ? const Color(0xFF2C2A26)
                  : const Color(0xFFF3F0EB),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: _showFortune
                    ? const Color(0xFF2C2A26)
                    : const Color(0xFFD4C9B8),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '✨',
                  style: TextStyle(
                    fontSize: 12,
                    color: _showFortune
                        ? const Color(0xFFFAFAF8)
                        : const Color(0xFF8C8880),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _showFortune ? '운세 닫기' : '오늘의 운세 보기',
                  style: GoogleFonts.notoSansKr(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _showFortune
                        ? const Color(0xFFFAFAF8)
                        : const Color(0xFF8C8880),
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: _showFortune
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAF8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFEDE9E2),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _fortune,
                      style: GoogleFonts.notoSansKr(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF3D3B37),
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
