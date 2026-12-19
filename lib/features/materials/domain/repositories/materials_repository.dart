import '../entities/material_entities.dart';

abstract class MaterialsRepository {
  Future<List<MaterialEntity>> getMaterials({
    String search = '',
    bool lowStockOnly = false,
    int limit = 100,
  });

  Future<List<MaterialEntity>?> getCachedMaterials({
    String search = '',
    bool lowStockOnly = false,
    int limit = 100,
  });

  Future<List<MaterialStoreStockEntity>> getMaterialStoreStock(String guid);
}
