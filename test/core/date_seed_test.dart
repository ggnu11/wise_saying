import 'package:flutter_test/flutter_test.dart';
import 'package:wise_saying/core/utils/date_seed.dart';

void main() {
  group('calculateStartIndex', () {
    test('returns 0 when total is 0', () {
      expect(calculateStartIndex(DateTime(2026, 4, 1), 0), 0);
    });

    test('2026-04-01 with 30 quotes', () {
      final result = calculateStartIndex(DateTime(2026, 4, 1), 30);
      final seed = 2026 * 10000 + 4 * 100 + 1;
      expect(result, seed % 30);
    });

    test('2026-01-01 with 30 quotes', () {
      final result = calculateStartIndex(DateTime(2026, 1, 1), 30);
      final seed = 2026 * 10000 + 1 * 100 + 1;
      expect(result, seed % 30);
    });

    test('2025-12-25 with 30 quotes', () {
      final result = calculateStartIndex(DateTime(2025, 12, 25), 30);
      final seed = 2025 * 10000 + 12 * 100 + 25;
      expect(result, seed % 30);
    });

    test('2026-04-02 with 30 quotes', () {
      final result = calculateStartIndex(DateTime(2026, 4, 2), 30);
      final seed = 2026 * 10000 + 4 * 100 + 2;
      expect(result, seed % 30);
    });

    test('different dates produce different indices', () {
      final a = calculateStartIndex(DateTime(2026, 4, 1), 30);
      final b = calculateStartIndex(DateTime(2026, 4, 2), 30);
      expect(a, isNot(equals(b)));
    });

    test('result is always within bounds', () {
      for (var day = 1; day <= 31; day++) {
        final result = calculateStartIndex(DateTime(2026, 1, day <= 28 ? day : 28), 30);
        expect(result, greaterThanOrEqualTo(0));
        expect(result, lessThan(30));
      }
    });
  });
}
