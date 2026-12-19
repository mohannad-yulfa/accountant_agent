import 'dart:typed_data';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/export_format.dart';

abstract class ExportRemoteDataSource {
  Future<Uint8List> downloadReport({
    required String endpoint,
    required ExportFormat format,
    Map<String, dynamic>? queryParameters,
  });
}

class ExportRemoteDataSourceImpl implements ExportRemoteDataSource {
  final DioClient _client;

  ExportRemoteDataSourceImpl(this._client);

  @override
  Future<Uint8List> downloadReport({
    required String endpoint,
    required ExportFormat format,
    Map<String, dynamic>? queryParameters,
  }) {
    return _client.getBytes(
      endpoint,
      queryParameters: {
        ...?queryParameters,
        'format': format.queryValue,
      },
    );
  }
}
