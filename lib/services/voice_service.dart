import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter/material.dart';

class VoiceService {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool available = false;

  Future<void> init() async {
    available = await _speech.initialize();
  }

  Future<String?> listen() async {
    if (!available) return null;

    String spoken = "";

    await _speech.listen(
      onResult: (result) {
        spoken = result.recognizedWords.toLowerCase();
      },
      pauseFor: const Duration(seconds: 2),
      listenFor: const Duration(seconds: 4),
      localeId: "en_US",
    );

    await Future.delayed(const Duration(seconds: 4));
    await _speech.stop();

    return spoken;
  }
}
