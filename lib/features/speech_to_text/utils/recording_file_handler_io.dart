import 'dart:io';
import 'dart:typed_data';

Future<Uint8List> readRecordingBytes(String path) {
  return File(path).readAsBytes();
}

Future<void> deleteRecording(String path) async {
  final file = File(path);

  if (await file.exists()) {
    await file.delete();
  }
}