import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../utils/recording_file_handler.dart' as recording_files;

class AudioRecordingService {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  String? _loadedAudioPath;

  AudioPlayer get player => _player;

  Future<bool> startRecording() async {
    if (!await _recorder.hasPermission()) return false;

    await stopPlayback();

    final timestamp = DateTime.now().millisecondsSinceEpoch;

    late final String path;
    late final RecordConfig config;

    if (kIsWeb) {
      path = '';

      config = const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      );
    } else {
      final directory = await getTemporaryDirectory();

      path = '${directory.path}/nepali_sathi_$timestamp.m4a';

      config = const RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 16000,
        numChannels: 1,
      );
    }

    await _recorder.start(config, path: path);
    return true;
  }

  Future<String?> stopRecording() {
    return _recorder.stop();
  }

  Future<void> preparePlayback(String audioPath) async {
    await _player.stop();

    if (kIsWeb) {
      await _player.setUrl(audioPath);
    } else {
      await _player.setFilePath(audioPath);
    }

    _loadedAudioPath = audioPath;
  }

  Future<void> togglePlayback(String audioPath) async {
    if (_loadedAudioPath != audioPath) {
      await preparePlayback(audioPath);
    }

    if (_player.processingState == ProcessingState.completed) {
      await _player.seek(Duration.zero);
    }

    if (_player.playing) {
      await _player.pause();
    } else {
      unawaited(_player.play());
    }
  }

  Future<void> stopPlayback() async {
    await _player.stop();
    _loadedAudioPath = null;
  }

  Future<void> dispose() async {
    await _recorder.dispose();
    await _player.dispose();
  }

  Future<Uint8List> readRecordingBytes(String path) {
  return recording_files.readRecordingBytes(path);
}

Future<void> deleteRecording(String path) {
  return recording_files.deleteRecording(path);
}
}