import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../config/app_config.dart';
import 'recorded_audio.dart';

/// One spoken instruction. [text] is always shown as a caption and is the
/// text-to-speech fallback. [speak] overrides what is spoken. [src] names a recorded file in
/// assets/audio/en-ZA/; when it is null, [recordedAudio] is looked up by [id].
class Cue {
  const Cue(this.id, this.text, {this.speak, this.src});

  final String id;
  final String text;
  final String? speak;
  final String? src;
}

/// Plays cues: the recorded en-ZA file when one exists, otherwise device text-to-speech.
/// All failures are swallowed so a missing voice never blocks a lesson, and a recording that
/// fails to play falls back to text-to-speech.
class AudioService {
  final FlutterTts _tts = FlutterTts();
  AudioPlayer? _player;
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
      await _player?.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (_) {}
  }

  /// The recorded file for a cue, if there is one.
  static String? recordedFile(Cue cue) => cue.src ?? recordedAudio[cue.id];

  /// Plays a recorded file to the end. Returns false if it could not be played.
  Future<bool> _playRecorded(String file) async {
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      final done = player.onPlayerComplete.first;
      await player.play(AssetSource('audio/en-ZA/$file'));
      // A long file is not an error: stop waiting, but do not speak over it.
      await done.timeout(AppConfig.speechTimeout, onTimeout: () {});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Speaks [cue]. Completes when speech ends, or after [AppConfig.speechTimeout].
  Future<void> say(Cue cue) async {
    if (_muted) return;
    final file = recordedFile(cue);
    if (file != null) {
      await _tts.stop().catchError((_) => null);
      if (await _playRecorded(file)) return;
    }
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
