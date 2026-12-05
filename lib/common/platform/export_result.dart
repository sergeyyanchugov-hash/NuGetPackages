sealed class ExportResult {
  const ExportResult();
}

final class ExportSaved extends ExportResult {
  final String path;

  const ExportSaved(this.path);
}

final class ExportDownloaded extends ExportResult {
  final String filename;

  const ExportDownloaded(this.filename);
}

final class ExportUnsupported extends ExportResult {
  const ExportUnsupported();
}

final class ExportFailed extends ExportResult {
  const ExportFailed();
}
