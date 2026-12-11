import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'export_result.dart';

Future<ExportResult> exportFile(String filename, String contents) async {
  try {
    final blob = web.Blob(
      <JSAny>[contents.toJS].toJS,
      web.BlobPropertyBag(type: 'application/json;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = filename;
    try {
      web.document.body?.append(anchor);
      anchor.click();
      return ExportDownloaded(filename);
    } finally {
      anchor.remove();
      Future<void>.delayed(
        const Duration(seconds: 1),
        () => web.URL.revokeObjectURL(url),
      );
    }
  } catch (_) {
    return const ExportFailed();
  }
}
