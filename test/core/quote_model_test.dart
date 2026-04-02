import 'package:flutter_test/flutter_test.dart';
import 'package:wise_saying/core/models/quote.dart';

void main() {
  group('Quote.fromJson', () {
    test('parses valid JSON correctly', () {
      final json = {
        'id': 1,
        'text': '인생은 자전거 타기와 같다.',
        'author': '알베르트 아인슈타인',
        'author_role': '물리학자',
        'category': '인생',
      };
      final quote = Quote.fromJson(json);
      expect(quote.id, 1);
      expect(quote.text, '인생은 자전거 타기와 같다.');
      expect(quote.author, '알베르트 아인슈타인');
      expect(quote.authorRole, '물리학자');
      expect(quote.category, '인생');
    });

    test('throws when id is missing', () {
      final json = {
        'text': '인생은 자전거 타기와 같다.',
        'author': '아인슈타인',
        'author_role': '물리학자',
        'category': '인생',
      };
      expect(() => Quote.fromJson(json), throwsA(anything));
    });

    test('throws when text is missing', () {
      final json = {
        'id': 1,
        'author': '아인슈타인',
        'author_role': '물리학자',
        'category': '인생',
      };
      expect(() => Quote.fromJson(json), throwsA(anything));
    });

    test('all fields accessible after parsing', () {
      final json = {
        'id': 5,
        'text': '용기란 두려움이 없는 것이 아니다.',
        'author': '넬슨 만델라',
        'author_role': '사회운동가',
        'category': '용기',
      };
      final quote = Quote.fromJson(json);
      expect(quote.id, 5);
      expect(quote.authorRole, '사회운동가');
      expect(quote.category, '용기');
    });
  });
}
