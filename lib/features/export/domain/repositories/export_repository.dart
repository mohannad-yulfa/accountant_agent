import 'dart:typed_data';
import '../entities/export_format.dart';

abstract class ExportRepository {
  Future<Uint8List> downloadReport({
    required String endpoint,
    required ExportFormat format,
    Map<String, dynamic>? queryParameters,
  });
}
