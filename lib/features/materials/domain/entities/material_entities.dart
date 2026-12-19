class MaterialEntity {
  final String guid;
  final String code;
  final String name;
  final String barCode;
  final String groupName;
  final String unit;
  final double stockQty;
  final double minLimit;
  final double consumerPrice;
  final double wholesalePrice;

  const MaterialEntity({
    required this.guid,
    required this.code,
    required this.name,
    required this.barCode,
    required this.groupName,
    required this.unit,
    required this.stockQty,
    required this.minLimit,
    required this.consumerPrice,
    required this.wholesalePrice,
  });

  bool get isLowStock =>
      stockQty <= 0 || (minLimit > 0 && stockQty <= minLimit);
}

class MaterialStoreStockEntity {
  final String storeGuid;
  final String storeCode;
  final String storeName;
  final double qty;
  final double reservedQty;

  const MaterialStoreStockEntity({
    required this.storeGuid,
    required this.storeCode,
    required this.storeName,
    required this.qty,
    required this.reservedQty,
  });
}
