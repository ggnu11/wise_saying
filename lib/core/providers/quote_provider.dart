import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/quote.dart';
import '../utils/date_seed.dart';

class QuoteState {
  final List<Quote> allQuotes;
  final List<Quote> filteredQuotes;
  final int currentIndex;
  final bool isLoading;
  final String? selectedCategory;

  const QuoteState({
    required this.allQuotes,
    required this.filteredQuotes,
    required this.currentIndex,
    required this.isLoading,
    this.selectedCategory,
  });

  QuoteState copyWith({
    List<Quote>? allQuotes,
    List<Quote>? filteredQuotes,
    int? currentIndex,
    bool? isLoading,
    String? selectedCategory,
    bool clearCategory = false,
  }) {
    return QuoteState(
      allQuotes: allQuotes ?? this.allQuotes,
      filteredQuotes: filteredQuotes ?? this.filteredQuotes,
      currentIndex: currentIndex ?? this.currentIndex,
      isLoading: isLoading ?? this.isLoading,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
    );
  }

  Quote? get currentQuote =>
      filteredQuotes.isEmpty ? null : filteredQuotes[currentIndex];

  List<String> get availableCategories {
    final cats = allQuotes.map((q) => q.category).toSet().toList()..sort();
    return ['전체', ...cats];
  }
}

class QuoteNotifier extends StateNotifier<QuoteState> {
  QuoteNotifier()
      : super(const QuoteState(
          allQuotes: [],
          filteredQuotes: [],
          currentIndex: 0,
          isLoading: true,
        )) {
    _loadQuotes();
  }

  Future<void> _loadQuotes() async {
    try {
      final raw = await rootBundle.loadString('assets/data/quotes.json');
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final quotes = (map['quotes'] as List)
          .map((e) => Quote.fromJson(e as Map<String, dynamic>))
          .toList();

      if (quotes.isEmpty) {
        state = state.copyWith(
          allQuotes: _fallbackQuotes,
          filteredQuotes: _fallbackQuotes,
          currentIndex: 0,
          isLoading: false,
        );
        return;
      }

      final startIndex = calculateStartIndex(DateTime.now(), quotes.length);
      state = state.copyWith(
        allQuotes: quotes,
        filteredQuotes: quotes,
        currentIndex: startIndex,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(
        allQuotes: _fallbackQuotes,
        filteredQuotes: _fallbackQuotes,
        currentIndex: 0,
        isLoading: false,
      );
    }
  }

  void next() {
    if (state.filteredQuotes.isEmpty) return;
    state = state.copyWith(
      currentIndex: (state.currentIndex + 1) % state.filteredQuotes.length,
    );
  }

  void previous() {
    if (state.filteredQuotes.isEmpty) return;
    state = state.copyWith(
      currentIndex: (state.currentIndex - 1 + state.filteredQuotes.length) %
          state.filteredQuotes.length,
    );
  }

  void selectCategory(String? category) {
    final filtered =
        (category == null || category == '전체')
            ? state.allQuotes
            : state.allQuotes
                .where((q) => q.category == category)
                .toList();

    state = state.copyWith(
      filteredQuotes: filtered,
      currentIndex: 0,
      selectedCategory: (category == '전체') ? null : category,
      clearCategory: (category == null || category == '전체'),
    );
  }

  static const _fallbackQuotes = [
    Quote(
      id: 0,
      text: '데이터를 불러올 수 없습니다. 잠시 후 다시 시도해 주세요.',
      author: '시스템',
      authorRole: '',
      category: '알림',
    ),
  ];
}

final quoteProvider = StateNotifierProvider<QuoteNotifier, QuoteState>(
  (ref) => QuoteNotifier(),
);
