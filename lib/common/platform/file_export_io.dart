import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'export_result.dart';

Future<ExportResult> exportFile(String filename, String contents) async {
  try {
    final directory = await getApplicationDocumentsDirectory();
    await directory.create(recursive: true);
    final file = File('${directory.path}${Platform.pathSeparator}$filename');
    await file.writeAsString(contents, flush: true);
    return ExportSaved(file.path);
  } on UnsupportedError {
    return const ExportUnsupported();
  } catch (_) {
    return const ExportFailed();
  }
}
