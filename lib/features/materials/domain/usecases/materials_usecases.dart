import '../entities/material_entities.dart';
import '../repositories/materials_repository.dart';

class GetMaterialsUseCase {
  final MaterialsRepository _repo;
  GetMaterialsUseCase(this._repo);

  Future<List<MaterialEntity>> call({
    String search = '',
    bool lowStockOnly = false,
    int limit = 100,
  }) =>
      _repo.getMaterials(
        search: search,
        lowStockOnly: lowStockOnly,
        limit: limit,
      );

  Future<List<MaterialEntity>?> cached({
    String search = '',
    bool lowStockOnly = false,
    int limit = 100,
  }) =>
      _repo.getCachedMaterials(
        search: search,
        lowStockOnly: lowStockOnly,
        limit: limit,
      );
}

class GetMaterialStoreStockUseCase {
  final MaterialsRepository _repo;
  GetMaterialStoreStockUseCase(this._repo);

  Future<List<MaterialStoreStockEntity>> call(String guid) =>
      _repo.getMaterialStoreStock(guid);
}
