class StocktakeItemEntity {
  final String materialGuid;
  final String materialCode;
  final String materialName;
  final String barCode;
  final String unit;
  final double systemQty;
  final double actualQty;
  final double unitPrice;
  final String notes;

  const StocktakeItemEntity({
    required this.materialGuid,
    required this.materialCode,
    required this.materialName,
    required this.barCode,
    required this.unit,
    required this.systemQty,
    required this.actualQty,
    required this.unitPrice,
    this.notes = '',
  });

  double get varianceQty =>
      double.parse((actualQty - systemQty).toStringAsFixed(4));
  double get varianceValue =>
      double.parse((varianceQty * unitPrice).toStringAsFixed(2));
  bool get isShortage => varianceQty < -0.0001;
  bool get isSurplus => varianceQty > 0.0001;
  bool get isMatched => !isShortage && !isSurplus;

  StocktakeItemEntity copyWith({
    double? actualQty,
    String? notes,
  }) {
    return StocktakeItemEntity(
      materialGuid: materialGuid,
      materialCode: materialCode,
      materialName: materialName,
      barCode: barCode,
      unit: unit,
      systemQty: systemQty,
      actualQty: actualQty ?? this.actualQty,
      unitPrice: unitPrice,
      notes: notes ?? this.notes,
    );
  }
}

class StocktakeSessionEntity {
  final String id;
  final String sourceKey;
  final String title;
  final String warehouseName;
  final String createdBy;
  final String notes;
  final String status; // DRAFT, PENDING, APPROVED, REJECTED
  final String syncState; // LOCAL_ONLY, PENDING_SYNC, SYNCED
  final String accountantNotes;
  final String createdAtUtc;
  final String updatedAtUtc;
  final String? reviewedAtUtc;
  final List<StocktakeItemEntity> items;
  final int? summaryTotalItems;
  final int? summaryDiscrepancyItems;
  final double? summaryShortageValue;
  final double? summarySurplusValue;
  final double? summaryNetVarianceValue;

  const StocktakeSessionEntity({
    required this.id,
    required this.sourceKey,
    required this.title,
    required this.warehouseName,
    required this.createdBy,
    required this.notes,
    required this.status,
    required this.syncState,
    required this.accountantNotes,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.reviewedAtUtc,
    required this.items,
    this.summaryTotalItems,
    this.summaryDiscrepancyItems,
    this.summaryShortageValue,
    this.summarySurplusValue,
    this.summaryNetVarianceValue,
  });

  int get totalItems => items.isNotEmpty ? items.length : (summaryTotalItems ?? 0);

  int get discrepancyItems => items.isNotEmpty
      ? items.where((i) => !i.isMatched).length
      : (summaryDiscrepancyItems ?? 0);

  double get shortageValue => items.isNotEmpty
      ? items
          .where((i) => i.isShortage)
          .fold(0.0, (s, i) => s + i.varianceValue.abs())
      : (summaryShortageValue ?? 0.0);

  double get surplusValue => items.isNotEmpty
      ? items
          .where((i) => i.isSurplus)
          .fold(0.0, (s, i) => s + i.varianceValue)
      : (summarySurplusValue ?? 0.0);

  double get netVarianceValue => items.isNotEmpty
      ? double.parse((surplusValue - shortageValue).toStringAsFixed(2))
      : (summaryNetVarianceValue ?? 0.0);

  bool get isEditable =>
      status == 'DRAFT' || status == 'REJECTED' || syncState != 'SYNCED';

  bool get isSynced => syncState == 'SYNCED';
  bool get isPendingSync => syncState == 'PENDING_SYNC';

  StocktakeSessionEntity copyWith({
    String? title,
    String? warehouseName,
    String? createdBy,
    String? notes,
    String? status,
    String? syncState,
    String? accountantNotes,
    String? updatedAtUtc,
    String? reviewedAtUtc,
    List<StocktakeItemEntity>? items,
  }) {
    return StocktakeSessionEntity(
      id: id,
      sourceKey: sourceKey,
      title: title ?? this.title,
      warehouseName: warehouseName ?? this.warehouseName,
      createdBy: createdBy ?? this.createdBy,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      syncState: syncState ?? this.syncState,
      accountantNotes: accountantNotes ?? this.accountantNotes,
      createdAtUtc: createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      reviewedAtUtc: reviewedAtUtc ?? this.reviewedAtUtc,
      items: items ?? this.items,
    );
  }
}
