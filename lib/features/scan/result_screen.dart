import 'package:flutter/material.dart';
import '../../core/services/tts_service.dart';
import '../../core/widgets/zoomable_text.dart';

class ResultScreen extends StatefulWidget {
  final String text;

  const ResultScreen({super.key, required this.text});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _bacakan() async {
    await TtsService.instance.stop();
    await TtsService.instance.speak(widget.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Scan')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              Expanded(child: ZoomableText(text: widget.text)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _bacakan,
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('Bacakan'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => TtsService.instance.stop(),
                      icon: const Icon(Icons.stop_rounded),
                      label: const Text('Berhenti'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}