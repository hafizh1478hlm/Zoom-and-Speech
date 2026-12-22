import 'package:flutter/material.dart';
import '../../core/services/tts_service.dart';
import '../../core/widgets/speech_buttons.dart';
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
              SpeechButtons(text: widget.text),
            ],
          ),
        ),
      ),
    );
  }
}