import 'package:flutter_test/flutter_test.dart';
import 'package:zoom_and_speech/core/services/ocr_service.dart';

void main() {
  group('OcrResult', () {
    test('success menyimpan teks dan blok, tanpa pesan error', () {
      final result = OcrResult.success('Baris satu\nBaris dua', [
        'Baris satu',
        'Baris dua',
      ]);

      expect(result.isSuccess, isTrue);
      expect(result.fullText, 'Baris satu\nBaris dua');
      expect(result.blocks, ['Baris satu', 'Baris dua']);
      expect(result.errorMessage, isNull);
    });

    test('empty: gagal, teks kosong, dan ada pesan untuk pengguna', () {
      final result = OcrResult.empty();

      expect(result.isSuccess, isFalse);
      expect(result.fullText, isEmpty);
      expect(result.blocks, isEmpty);
      expect(result.errorMessage, contains('Tidak ada teks yang terdeteksi'));
    });

    test('failure: gagal dan membawa pesan yang diberikan', () {
      final result = OcrResult.failure('Gagal memproses gambar: contoh');

      expect(result.isSuccess, isFalse);
      expect(result.fullText, isEmpty);
      expect(result.blocks, isEmpty);
      expect(result.errorMessage, 'Gagal memproses gambar: contoh');
    });
  });
}
