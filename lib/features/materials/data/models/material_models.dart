import '../../domain/entities/material_entities.dart';

class MaterialModel extends MaterialEntity {
  const MaterialModel({
    required super.guid,
    required super.code,
    required super.name,
    required super.barCode,
    required super.groupName,
    required super.unit,
    required super.stockQty,
    required super.minLimit,
    required super.consumerPrice,
    required super.wholesalePrice,
  });

  factory MaterialModel.fromJson(Map<String, dynamic> json) => MaterialModel(
        guid: json['guid']?.toString() ?? '',
        code: json['code']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        barCode: json['barCode']?.toString() ?? '',
        groupName: json['groupName']?.toString() ?? 'عام',
        unit: json['unit']?.toString() ?? 'قطعة',
        stockQty: (json['stockQty'] as num?)?.toDouble() ?? 0.0,
        minLimit: (json['minLimit'] as num?)?.toDouble() ?? 0.0,
        consumerPrice: (json['consumerPrice'] as num?)?.toDouble() ?? 0.0,
        wholesalePrice: (json['wholesalePrice'] as num?)?.toDouble() ?? 0.0,
      );
}

class MaterialStoreStockModel extends MaterialStoreStockEntity {
  const MaterialStoreStockModel({
    required super.storeGuid,
    required super.storeCode,
    required super.storeName,
    required super.qty,
    required super.reservedQty,
  });

  factory MaterialStoreStockModel.fromJson(Map<String, dynamic> json) =>
      MaterialStoreStockModel(
        storeGuid: json['storeGuid']?.toString() ?? '',
        storeCode: json['storeCode']?.toString() ?? '',
        storeName: json['storeName']?.toString() ?? '',
        qty: (json['qty'] as num?)?.toDouble() ?? 0.0,
        reservedQty: (json['reservedQty'] as num?)?.toDouble() ?? 0.0,
      );
}
