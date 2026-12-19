import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/sync_models.dart';

abstract class SettingsRemoteDataSource {
  Future<SyncResultModel> triggerSync({String? source});
}

class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  final DioClient _client;

  SettingsRemoteDataSourceImpl(this._client);

  @override
  Future<SyncResultModel> triggerSync({String? source}) async {
    final data = await _client.post(
      ApiEndpoints.syncNow,
      queryParameters: source != null ? {'source': source} : null,
    );
    return SyncResultModel.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
