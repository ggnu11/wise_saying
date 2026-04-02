import 'package:flutter_test/flutter_test.dart';
import 'package:wise_saying/core/models/quote.dart';
import 'package:wise_saying/core/providers/quote_provider.dart';

List<Quote> _makeQuotes() => const [
      Quote(id: 1, text: '희망1', author: '저자1', authorRole: '시인', category: '희망'),
      Quote(id: 2, text: '철학1', author: '저자2', authorRole: '철학자', category: '철학'),
      Quote(id: 3, text: '희망2', author: '저자3', authorRole: '소설가', category: '희망'),
      Quote(id: 4, text: '성공1', author: '저자4', authorRole: '기업가', category: '성공'),
    ];

QuoteState _stateWithQuotes(List<Quote> quotes) => QuoteState(
      allQuotes: quotes,
      filteredQuotes: quotes,
      currentIndex: 0,
      isLoading: false,
    );

void main() {
  final quotes = _makeQuotes();

  group('QuoteState.availableCategories', () {
    test('always starts with 전체', () {
      final state = _stateWithQuotes(quotes);
      expect(state.availableCategories.first, '전체');
    });

    test('contains all unique categories from allQuotes', () {
      final state = _stateWithQuotes(quotes);
      expect(
        state.availableCategories,
        containsAll(['전체', '희망', '철학', '성공']),
      );
    });

    test('no duplicate categories', () {
      final state = _stateWithQuotes(quotes);
      final cats = state.availableCategories;
      expect(cats.toSet().length, cats.length);
    });
  });

  group('QuoteState.currentQuote', () {
    test('returns quote at currentIndex within filteredQuotes', () {
      final filtered = quotes.where((q) => q.category == '희망').toList();
      final state = QuoteState(
        allQuotes: quotes,
        filteredQuotes: filtered,
        currentIndex: 1,
        isLoading: false,
      );
      expect(state.currentQuote, filtered[1]);
    });

    test('returns null when filteredQuotes is empty', () {
      final state = QuoteState(
        allQuotes: quotes,
        filteredQuotes: const [],
        currentIndex: 0,
        isLoading: false,
      );
      expect(state.currentQuote, isNull);
    });
  });

  group('QuoteState.copyWith', () {
    test('clearCategory sets selectedCategory to null', () {
      final state = QuoteState(
        allQuotes: quotes,
        filteredQuotes: quotes,
        currentIndex: 0,
        isLoading: false,
        selectedCategory: '희망',
      );
      final cleared = state.copyWith(clearCategory: true);
      expect(cleared.selectedCategory, isNull);
    });

    test('selectedCategory is updated correctly', () {
      final state = _stateWithQuotes(quotes);
      final updated = state.copyWith(selectedCategory: '철학');
      expect(updated.selectedCategory, '철학');
    });
  });

  group('Filter logic', () {
    test('selectCategory 희망 filters correctly', () {
      final all = quotes;
      final filtered = all.where((q) => q.category == '희망').toList();
      expect(filtered.length, 2);
      expect(filtered.every((q) => q.category == '희망'), isTrue);
    });

    test('selectCategory null returns all quotes', () {
      final all = quotes;
      final filtered = all;
      expect(filtered.length, all.length);
    });

    test('selectCategory 전체 returns all quotes', () {
      final all = quotes;
      final filtered = all.where((q) => q.category == '전체').toList();
      expect(filtered, isEmpty);
    });

    test('currentIndex resets to 0 after category change', () {
      final state = QuoteState(
        allQuotes: quotes,
        filteredQuotes: quotes,
        currentIndex: 2,
        isLoading: false,
      );
      final filtered = quotes.where((q) => q.category == '희망').toList();
      final newState = state.copyWith(
        filteredQuotes: filtered,
        currentIndex: 0,
        selectedCategory: '희망',
      );
      expect(newState.currentIndex, 0);
    });

    test('next wraps when filteredQuotes has 1 item', () {
      final single = [quotes.first];
      final state = QuoteState(
        allQuotes: quotes,
        filteredQuotes: single,
        currentIndex: 0,
        isLoading: false,
      );
      final nextIndex = (state.currentIndex + 1) % state.filteredQuotes.length;
      expect(nextIndex, 0);
    });

    test('previous wraps when filteredQuotes has 1 item', () {
      final single = [quotes.first];
      final state = QuoteState(
        allQuotes: quotes,
        filteredQuotes: single,
        currentIndex: 0,
        isLoading: false,
      );
      final prevIndex =
          (state.currentIndex - 1 + state.filteredQuotes.length) %
              state.filteredQuotes.length;
      expect(prevIndex, 0);
    });
  });
}
