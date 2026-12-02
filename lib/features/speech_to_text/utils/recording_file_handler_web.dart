import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:web/web.dart' as web;

Future<Uint8List> readRecordingBytes(String path) async {
  final response = await http.get(Uri.parse(path));

  if (response.statusCode != 200) {
    throw Exception('Could not read browser recording.');
  }

  return response.bodyBytes;
}

Future<void> deleteRecording(String path) async {
  if (path.startsWith('blob:')) {
    web.URL.revokeObjectURL(path);
  }
}