import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ZoomableText extends StatefulWidget {
  final String text;
  const ZoomableText({super.key, required this.text});

  @override
  State<ZoomableText> createState() => _ZoomableTextState();
}

class _ZoomableTextState extends State<ZoomableText> {
  static const double _min = 16;
  static const double _max = 48;
  static const double _step = 4;

  double _size = 24;

  void _change(double delta) {
    setState(() => _size = (_size + delta).clamp(_min, _max));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton.filledTonal(
              onPressed: _size > _min ? () => _change(-_step) : null,
              tooltip: 'Perkecil teks',
              style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
              icon: const Icon(Icons.text_decrease_rounded, size: 26),
            ),
            Expanded(
              child: Slider(
                value: _size,
                min: _min,
                max: _max,
                divisions: ((_max - _min) / _step).round(),
                label: '${_size.round()}',
                onChanged: (v) => setState(() => _size = v),
              ),
            ),
            IconButton.filledTonal(
              onPressed: _size < _max ? () => _change(_step) : null,
              tooltip: 'Perbesar teks',
              style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
              icon: const Icon(Icons.text_increase_rounded, size: 26),
            ),
          ],
        ),
        const SizedBox(height: 8),

        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              child: Text(
                widget.text,
                style: TextStyle(
                  fontSize: _size,
                  height: 1.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}