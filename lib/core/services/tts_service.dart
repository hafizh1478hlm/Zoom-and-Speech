import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SpeechSpeed {
  slow('Lambat', 0.3),
  normal('Normal', 0.45),
  fast('Cepat', 0.65);

  final String label;
  final double rate;
  const SpeechSpeed(this.label, this.rate);
}

/// Status pembacaan teks (US-06).
enum TtsStatus { idle, speaking, paused }

class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  static const _kSpeed = 'tts_speed';
  static const _kVolume = 'tts_volume';

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  SpeechSpeed _speed = SpeechSpeed.normal;
  double _volume = 1.0;

  /// Teks yang sedang dibacakan atau dijeda (null jika idle).
  String? _currentText;

  /// Status TTS yang didengarkan UI. Dipakai bersama oleh semua layar.
  final ValueNotifier<TtsStatus> status = ValueNotifier(TtsStatus.idle);

  SpeechSpeed get speed => _speed;
  double get volume => _volume;
  String? get currentText => _currentText;

  /// Memuat pengaturan tersimpan dan menerapkannya ke mesin TTS.
  Future<void> init() async {
    if (_ready) return;

    final prefs = await SharedPreferences.getInstance();

    final speedIndex = prefs.getInt(_kSpeed) ?? SpeechSpeed.normal.index;
    _speed = (speedIndex >= 0 && speedIndex < SpeechSpeed.values.length)
        ? SpeechSpeed.values[speedIndex]
        : SpeechSpeed.normal;

    final savedVolume = prefs.getDouble(_kVolume) ?? 1.0;
    _volume = savedVolume.clamp(0.1, 1.0).toDouble();

    _tts.setStartHandler(() => status.value = TtsStatus.speaking);
    _tts.setContinueHandler(() => status.value = TtsStatus.speaking);
    _tts.setPauseHandler(() => status.value = TtsStatus.paused);
    _tts.setCompletionHandler(_toIdle);
    _tts.setCancelHandler(_toIdle);
    _tts.setErrorHandler((_) => _toIdle());

    await _tts.setLanguage('id-ID');
    await _tts.setPitch(1.0);
    await _apply();
    _ready = true;
  }

  void _toIdle() {
    _currentText = null;
    status.value = TtsStatus.idle;
  }

  Future<void> _apply() async {
    await _tts.setSpeechRate(_speed.rate);
    await _tts.setVolume(_volume);
  }

  Future<void> setSpeed(SpeechSpeed speed) async {
    await init();
    _speed = speed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kSpeed, speed.index);
    await _apply();
  }

  Future<void> setVolume(double volume) async {
    await init();
    _volume = volume.clamp(0.1, 1.0).toDouble();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kVolume, _volume);
    await _apply();
  }

  /// Membacakan teks dari awal (posisi jeda sebelumnya dibuang).
  Future<void> speak(String text) async {
    await init();
    await stop();
    _currentText = text;
    await _tts.speak(text);
  }

  /// Menjeda pembacaan (US-06).
  ///
  /// Catatan: di Android, plugin mencatat posisi lewat onRangeStart yang
  /// hanya ada di API >= 26. Di bawah itu, Lanjutkan akan membaca dari awal
  /// (best effort).
  Future<void> pause() async {
    if (status.value != TtsStatus.speaking) return;
    // Set lebih dulu agar ketukan ganda tidak memanggil pause() dua kali
    // (plugin memotong teks lagi setiap pause dan bisa melompati kalimat).
    status.value = TtsStatus.paused;
    try {
      await _tts.pause();
    } catch (_) {
      await stop();
    }
  }

  /// Melanjutkan dari posisi jeda terakhir (US-06).
  ///
  /// Sengaja tidak lewat [speak] karena stop() di plugin menghapus posisi
  /// jeda. Di Android, memanggil speak() dengan teks yang sama saat sedang
  /// dijeda membuat plugin membacakan sisa teksnya saja.
  Future<void> resume() async {
    final text = _currentText;
    if (status.value != TtsStatus.paused || text == null) return;
    status.value = TtsStatus.speaking;
    await _tts.speak(text);
  }

  /// Menghentikan pembacaan; status selalu kembali ke idle.
  Future<void> stop() async {
    _toIdle();
    await _tts.stop();
  }
}
