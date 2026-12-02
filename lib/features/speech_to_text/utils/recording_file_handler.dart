import 'dart:typed_data';

import 'recording_file_handler_stub.dart'
    if (dart.library.io) 'recording_file_handler_io.dart'
    if (dart.library.js_interop) 'recording_file_handler_web.dart' as platform;

Future<Uint8List> readRecordingBytes(String path) =>
    platform.readRecordingBytes(path);

Future<void> deleteRecording(String path) =>
    platform.deleteRecording(path);