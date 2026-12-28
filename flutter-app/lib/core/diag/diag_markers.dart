import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Diagnostic phase markers (temporary, user-approved 2026-12-28).
///
/// Appends `PHASE <name> ts=<epoch>` lines to the same report file the
/// native crash reporter writes (`files/crashdiag/report.txt`). If the
/// process dies instantly, [DiagActivity] shows the last marker reached,
/// which pinpoints where startup stopped. Nothing is uploaded anywhere.
abstract final class DiagMarkers {
  static Future<File?> _reportFile() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final crashDir = Directory('${dir.path}/crashdiag');
      if (!crashDir.existsSync()) crashDir.createSync(recursive: true);
      return File('${crashDir.path}/report.txt');
    } catch (e) {
      debugPrint('DiagMarkers: cannot resolve report file: $e');
      return null;
    }
  }

  static Future<void> mark(String phase) async {
    try {
      final file = await _reportFile();
      if (file == null) return;
      final ts = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await file.writeAsString('PHASE dart-$phase ts=$ts\n', mode: FileMode.append);
    } catch (e) {
      debugPrint('DiagMarkers.mark($phase) failed: $e');
    }
  }
}
