import 'dart:typed_data';
import '../../domain/entities/export_format.dart';
import '../../domain/repositories/export_repository.dart';
import '../datasources/export_remote_datasource.dart';

class ExportRepositoryImpl implements ExportRepository {
  final ExportRemoteDataSource _remoteDataSource;

  ExportRepositoryImpl(this._remoteDataSource);

  @override
  Future<Uint8List> downloadReport({
    required String endpoint,
    required ExportFormat format,
    Map<String, dynamic>? queryParameters,
  }) {
    return _remoteDataSource.downloadReport(
      endpoint: endpoint,
      format: format,
      queryParameters: queryParameters,
    );
  }
}
