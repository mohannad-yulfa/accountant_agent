import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/stocktake_models.dart';

abstract class StocktakeRemoteDataSource {
  Future<List<StocktakeSessionModel>> listRemoteSessions({int limit = 100});
  Future<StocktakeSessionModel> getRemoteSession(String id);
  Future<StocktakeSessionModel> submitSession(StocktakeSessionModel session);
  Future<void> deleteRemoteSession(String id);
}

class StocktakeRemoteDataSourceImpl implements StocktakeRemoteDataSource {
  final DioClient _client;

  StocktakeRemoteDataSourceImpl(this._client);

  @override
  Future<List<StocktakeSessionModel>> listRemoteSessions({
    int limit = 100,
  }) async {
    final data = await _client.get(
      ApiEndpoints.stagingStocktakes,
      queryParameters: {'limit': limit},
    );
    return (data as List)
        .whereType<Map>()
        .map(
          (e) => StocktakeSessionModel.fromJson(
            Map<String, dynamic>.from(e),
            overrideSyncState: 'SYNCED',
          ),
        )
        .toList();
  }

  @override
  Future<StocktakeSessionModel> getRemoteSession(String id) async {
    final data = await _client.get(ApiEndpoints.stagingStocktakeById(id));
    return StocktakeSessionModel.fromJson(
      Map<String, dynamic>.from(data as Map),
      overrideSyncState: 'SYNCED',
    );
  }

  @override
  Future<StocktakeSessionModel> submitSession(
    StocktakeSessionModel session,
  ) async {
    final data = await _client.post(
      ApiEndpoints.stagingStocktakes,
      data: session.toSubmitRequestJson(),
    );
    return StocktakeSessionModel.fromJson(
      Map<String, dynamic>.from(data as Map),
      overrideSyncState: 'SYNCED',
    );
  }

  @override
  Future<void> deleteRemoteSession(String id) async {
    await _client.delete(ApiEndpoints.stagingStocktakeById(id));
  }
}
