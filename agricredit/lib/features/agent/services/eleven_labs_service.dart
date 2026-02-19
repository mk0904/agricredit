import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';

class ElevenLabsService {
  static const _apiKey = 'sk_e14b3bc4192a196f27d9144dddadaa60e55bdf88043ffdf0';
  static const _voiceId = 'JBFqnCBsd6RMkjVDRZzb'; // George
  static const _baseUrl = 'https://api.elevenlabs.io/v1/text-to-speech';
  
  final AudioPlayer _player = AudioPlayer();

  ElevenLabsService() {
    // Configure audio context to play on speaker (Media mode)
    _player.setAudioContext(AudioContext(
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.playback, // Playback = Speaker, PlayAndRecord = Earpiece
        options: {AVAudioSessionOptions.mixWithOthers},
      ),
      android: AudioContextAndroid(
        isSpeakerphoneOn: true,
        stayAwake: true,
        contentType: AndroidContentType.music, // Treat as music/media for loud speaker
        usageType: AndroidUsageType.media,
        audioFocus: AndroidAudioFocus.gainTransientMayDuck,
      ),
    ));
  }

  Future<void> speak(String text) async {
    try {
      if (text.isEmpty) return;
      debugPrint('[ElevenLabs] Speaking: "$text"');
      
      final url = Uri.parse('$_baseUrl/$_voiceId?optimize_streaming_latency=3');
      final response = await http.post(
        url,
        headers: {
          'xi-api-key': _apiKey,
          'Content-Type': 'application/json',
          'Accept': 'audio/mpeg',
        },
        body: jsonEncode({
          "text": text,
          "model_id": "eleven_turbo_v2_5", // Faster low-latency model
          "voice_settings": {
            "stability": 0.5,
            "similarity_boost": 0.75
          }
        }),
      );

      debugPrint('[ElevenLabs] Response Code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        debugPrint('[ElevenLabs] Received ${bytes.length} bytes of audio');
        
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/tts_output.mp3');
        await file.writeAsBytes(bytes);
        
        await _player.play(DeviceFileSource(file.path));
        debugPrint('[ElevenLabs] Playing audio...');
      } else {
        debugPrint('[ElevenLabs] Error: ${response.body}');
      }
    } catch (e) {
      debugPrint('[ElevenLabs] Exception: $e');
    }
  }

  Future<void> stop() async {
    await _player.stop();
  }
}
