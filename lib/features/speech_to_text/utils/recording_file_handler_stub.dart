import 'dart:typed_data';

Future<Uint8List> readRecordingBytes(String path) async {
  throw UnsupportedError('Recording is not supported on this platform.');
}

Future<void> deleteRecording(String path) async {}