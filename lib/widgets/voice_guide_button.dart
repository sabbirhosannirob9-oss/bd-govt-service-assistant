import 'package:flutter/material.dart';
import '../services/tts_service.dart';

class VoiceGuideButton extends StatefulWidget {
  final String textToRead;
  final String label;

  const VoiceGuideButton({
    super.key,
    required this.textToRead,
    this.label = 'ভয়েস নির্দেশিকা শুনুন',
  });

  @override
  State<VoiceGuideButton> createState() => _VoiceGuideButtonState();
}

class _VoiceGuideButtonState extends State<VoiceGuideButton> {
  final BanglaTtsService _tts = BanglaTtsService();
  bool _playing = false;

  Future<void> _toggleSpeech() async {
    if (_playing) {
      await _tts.stop();
      setState(() => _playing = false);
    } else {
      setState(() => _playing = true);
      await _tts.speak(widget.textToRead);
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _toggleSpeech,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              _playing ? const Color(0xFFF42A41) : const Color(0xFF006A4E),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 3,
        ),
        icon: Icon(
          _playing ? Icons.stop_circle_outlined : Icons.volume_up_rounded,
          size: 30,
        ),
        label: Text(
          _playing ? 'ভয়েস বন্ধ করুন' : widget.label,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
