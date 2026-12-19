import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/material_entities.dart';
import '../../domain/usecases/materials_usecases.dart';

class MaterialsController extends GetxController {
  final GetMaterialsUseCase _getMaterials;
  final GetMaterialStoreStockUseCase _getStoreStock;

  MaterialsController({
    required GetMaterialsUseCase getMaterials,
    required GetMaterialStoreStockUseCase getStoreStock,
  })  : _getMaterials = getMaterials,
        _getStoreStock = getStoreStock;

  final TextEditingController searchTextCtrl = TextEditingController();
  final RxList<MaterialEntity> items = <MaterialEntity>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxBool lowStockOnly = false.obs;

  int get lowStockVisibleCount => items.where((m) => m.isLowStock).length;
  int get healthyVisibleCount => items.length - lowStockVisibleCount;

  @override
  void onInit() {
    super.onInit();
    debounce<String>(
      searchQuery,
      (_) => fetchMaterials(),
      time: const Duration(milliseconds: 350),
    );
    fetchMaterials();
  }

  @override
  void onClose() {
    searchTextCtrl.dispose();
    super.onClose();
  }

  void clearSearch() {
    searchTextCtrl.clear();
    searchQuery.value = '';
    fetchMaterials();
  }

  Future<void> fetchMaterials({bool clearMemory = false}) async {
    if (clearMemory) {
      items.clear();
    }

    if (items.isEmpty) {
      try {
        final cached = await _getMaterials.cached(
          search: searchQuery.value,
          lowStockOnly: lowStockOnly.value,
        );
        if (cached != null) {
          items.assignAll(cached);
        }
      } catch (_) {}
    }

    isLoading.value = true;
    errorMessage.value = '';
    try {
      items.assignAll(await _getMaterials(
        search: searchQuery.value,
        lowStockOnly: lowStockOnly.value,
      ));
    } catch (e) {
      if (items.isEmpty) {
        errorMessage.value = e.toString();
      }
    } finally {
      isLoading.value = false;
    }
  }

  void toggleLowStock(bool value) {
    lowStockOnly.value = value;
    fetchMaterials();
  }

  Future<List<MaterialStoreStockEntity>> fetchStoreStock(String guid) =>
      _getStoreStock(guid);
}
