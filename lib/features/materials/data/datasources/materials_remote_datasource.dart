import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/material_models.dart';

abstract class MaterialsRemoteDataSource {
  Future<List<MaterialModel>> getMaterials({
    String search = '',
    bool lowStockOnly = false,
    int limit = 100,
  });

  Future<List<MaterialStoreStockModel>> getMaterialStoreStock(String guid);
}

class MaterialsRemoteDataSourceImpl implements MaterialsRemoteDataSource {
  final DioClient _client;

  MaterialsRemoteDataSourceImpl(this._client);

  @override
  Future<List<MaterialModel>> getMaterials({
    String search = '',
    bool lowStockOnly = false,
    int limit = 100,
  }) async {
    final data = await _client.get(
      ApiEndpoints.materials,
      queryParameters: {
        'search': search,
        'lowStockOnly': lowStockOnly,
        'limit': limit,
      },
    );
    return (data as List)
        .map((e) => MaterialModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<List<MaterialStoreStockModel>> getMaterialStoreStock(
      String guid) async {
    final data = await _client.get(ApiEndpoints.materialStock(guid));
    return (data as List)
        .map((e) => MaterialStoreStockModel.fromJson(
            Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
