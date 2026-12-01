import 'package:flutter_tts/flutter_tts.dart';

import '../config/app_config.dart';

/// One spoken instruction. [text] is always shown as a caption and is the
/// text-to-speech fallback. [speak] overrides what is spoken. [src] is reserved
/// for recorded en-ZA audio (not wired yet).
class Cue {
  const Cue(this.id, this.text, {this.speak, this.src});

  final String id;
  final String text;
  final String? speak;
  final String? src;
}

/// Plays cues with device text-to-speech until recorded audio exists.
/// All failures are swallowed so a missing voice never blocks a lesson.
class AudioService {
  final FlutterTts _tts = FlutterTts();
  bool _muted = false;
  bool _ready = false;

  set muted(bool value) {
    _muted = value;
    if (value) stop();
  }

  Future<void> _init() async {
    if (_ready) return;
    _ready = true;
    try {
      await _tts.awaitSpeakCompletion(true);
      var lang = 'en-ZA';
      if (await _tts.isLanguageAvailable(lang) != true) lang = 'en-GB';
      await _tts.setLanguage(lang);
      await _tts.setSpeechRate(0.4);
      await _tts.setPitch(1.1);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  /// Speaks [cue]. Completes when speech ends, or after [AppConfig.speechTimeout].
  Future<void> say(Cue cue) async {
    if (_muted) return;
    final text = cue.speak ?? cue.text;
    if (text.isEmpty) return;
    try {
      await (() async {
        await _init();
        await _tts.stop();
        await _tts.speak(text);
      })()
          .timeout(AppConfig.speechTimeout);
    } catch (_) {}
  }
}
