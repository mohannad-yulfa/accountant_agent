import 'dart:typed_data';
import '../entities/export_format.dart';
import '../repositories/export_repository.dart';

class ExportReportUseCase {
  final ExportRepository _repository;

  ExportReportUseCase(this._repository);

  Future<Uint8List> call({
    required String endpoint,
    required ExportFormat format,
    Map<String, dynamic>? queryParameters,
  }) {
    return _repository.downloadReport(
      endpoint: endpoint,
      format: format,
      queryParameters: queryParameters,
    );
  }
}
