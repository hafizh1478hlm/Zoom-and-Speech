import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/theme/app_colors.dart';
import '../welcome/welcome_screen.dart';

class VoiceSettingsScreen extends StatefulWidget {
  const VoiceSettingsScreen({super.key});

  @override
  State<VoiceSettingsScreen> createState() => _VoiceSettingsScreenState();
}

class _VoiceSettingsScreenState extends State<VoiceSettingsScreen> {
  final TtsService _tts = TtsService.instance;

  SpeechSpeed _speed = SpeechSpeed.normal;
  double _volume = 1.0;
  bool _loaded = false;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _tts.init();
    if (!mounted) return;
    setState(() {
      _speed = _tts.speed;
      _volume = _tts.volume;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  /// Keluar dari akun Google, lalu kembali ke halaman pembuka
  /// dengan stack navigasi yang sudah dibersihkan.
  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppColors.surface,
        title: const Text(
          'Keluar dari akun?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: AppColors.textPrimary,
          ),
        ),
        content: const Text(
          'Riwayat tetap tersimpan di HP ini dan akan muncul lagi jika Anda masuk dengan akun yang sama.',
          style: TextStyle(
            fontSize: 16,
            height: 1.4,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _signingOut = true);

    try {
      await _tts.stop();
      await AuthService.instance.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (_) => false,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal keluar. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final volumePercent = (_volume * 100).round();
    final user = AuthService.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text('Suara', style: textTheme.headlineMedium),
                const SizedBox(height: 16),

                // US-07 AC 1: kecepatan bicara lambat/normal/cepat
                Text('Kecepatan bicara', style: textTheme.labelLarge),
                const SizedBox(height: 12),
                SegmentedButton<SpeechSpeed>(
                  segments: [
                    for (final s in SpeechSpeed.values)
                      ButtonSegment<SpeechSpeed>(
                        value: s,
                        label: Text(s.label),
                      ),
                  ],
                  selected: {_speed},
                  onSelectionChanged: (selection) async {
                    final value = selection.first;
                    setState(() => _speed = value);
                    await _tts.setSpeed(value);
                  },
                ),
                const SizedBox(height: 32),

                // US-07 AC 2: volume terpisah dari volume sistem HP
                Text('Volume suara: $volumePercent%', style: textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(
                  'Volume ini terpisah dari volume HP.',
                  style: textTheme.bodySmall,
                ),
                Slider(
                  value: _volume,
                  min: 0.1,
                  max: 1.0,
                  divisions: 9,
                  label: '$volumePercent%',
                  onChanged: (v) => setState(() => _volume = v),
                  onChangeEnd: (v) => _tts.setVolume(v),
                ),
                const SizedBox(height: 24),

                FilledButton.icon(
                  onPressed: () => _tts.speak(
                    'Ini contoh suara pembacaan teks dengan pengaturan Anda.',
                  ),
                  icon: const Icon(Icons.volume_up_rounded, size: 28),
                  label: const Text('Tes Suara'),
                ),

                // Bagian akun: hanya untuk pengguna yang masuk dengan Google
                if (user != null) ...[
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text('Akun', style: textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Masuk sebagai ${user.email ?? 'akun Google'}',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _signingOut ? null : _confirmSignOut,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(60),
                      foregroundColor: AppColors.accent,
                      side: BorderSide(
                        color: _signingOut
                            ? AppColors.textSecondary.withValues(alpha: 0.4)
                            : AppColors.accent,
                        width: 1.8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: textTheme.labelLarge,
                    ),
                    icon: _signingOut
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          )
                        : const Icon(Icons.logout_rounded, size: 28),
                    label: Text(_signingOut ? 'Memproses...' : 'Keluar'),
                  ),
                ],
              ],
            ),
    );
  }
}