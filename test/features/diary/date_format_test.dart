import 'package:calorie_track/features/diary/utils/record_date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('record date formatting', () {
    test('formats date as yyyy-MM-dd', () {
      expect(formatRecordDate(DateTime(2026, 5, 7)), '2026-05-07');
      expect(formatRecordDate(DateTime(2026, 11, 30)), '2026-11-30');
    });
  });
}
