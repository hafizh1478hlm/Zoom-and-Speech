import 'package:flutter/material.dart';
import '../services/tts_service.dart';
import '../theme/app_colors.dart';

/// Tombol suara bersama (US-06): Bacakan / Jeda / Lanjutkan + Berhenti.
/// Dipakai di dialog hasil scan, layar Hasil Scan, dan detail riwayat.
class SpeechButtons extends StatelessWidget {
  final String text;

  const SpeechButtons({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final tts = TtsService.instance;

    return ValueListenableBuilder<TtsStatus>(
      valueListenable: tts.status,
      builder: (context, status, _) {
        // Hanya ikuti status jika yang sedang dibaca adalah teks milik widget ini.
        final mine = tts.currentText == text;
        final current = mine ? status : TtsStatus.idle;

        final (IconData icon, String label, VoidCallback onPressed) =
            switch (current) {
          TtsStatus.idle => (
              Icons.volume_up_rounded,
              'Bacakan',
              () => tts.speak(text),
            ),
          TtsStatus.speaking => (
              Icons.pause_rounded,
              'Jeda',
              () => tts.pause(),
            ),
          TtsStatus.paused => (
              Icons.play_arrow_rounded,
              'Lanjutkan',
              () => tts.resume(),
            ),
        };

        return Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: onPressed,
                icon: Icon(icon, size: 28),
                label: Text(label),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: current == TtsStatus.idle ? null : () => tts.stop(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(60),
                  foregroundColor: AppColors.primary,
                  side: BorderSide(
                    color: current == TtsStatus.idle
                        ? AppColors.textSecondary.withValues(alpha: 0.4)
                        : AppColors.primary,
                    width: 1.8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.stop_rounded, size: 28),
                label: const Text('Berhenti'),
              ),
            ),
          ],
        );
      },
    );
  }
}
