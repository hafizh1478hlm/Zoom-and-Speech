import 'package:flutter_test/flutter_test.dart';
import 'package:zoom_and_speech/core/services/history_service.dart';

void main() {
  group('HistoryItem', () {
    final createdAt = DateTime(2026, 3, 5, 7, 9, 30, 123, 456);
    final item = HistoryItem(
      id: '1741136970123456',
      text: 'Tepung terigu, gula,\nminyak nabati',
      createdAt: createdAt,
    );

    test('toJson menghasilkan id, text, dan createdAt format ISO 8601', () {
      final json = item.toJson();

      expect(json['id'], '1741136970123456');
      expect(json['text'], 'Tepung terigu, gula,\nminyak nabati');
      expect(json['createdAt'], createdAt.toIso8601String());
    });

    test('fromJson membaca map dengan benar', () {
      final parsed = HistoryItem.fromJson({
        'id': 'abc',
        'text': 'Halo',
        'createdAt': '2026-12-16T08:30:00.000',
      });

      expect(parsed.id, 'abc');
      expect(parsed.text, 'Halo');
      expect(parsed.createdAt, DateTime(2026, 12, 16, 8, 30));
    });

    test('bolak-balik toJson -> fromJson menghasilkan data yang sama', () {
      final restored = HistoryItem.fromJson(item.toJson());

      expect(restored.id, item.id);
      expect(restored.text, item.text);
      expect(restored.createdAt, item.createdAt);
    });

    test('formattedDate memakai format dd/MM/yyyy HH:mm dengan nol di depan',
        () {
      expect(item.formattedDate, '05/03/2026 07:09');
    });
  });
}
