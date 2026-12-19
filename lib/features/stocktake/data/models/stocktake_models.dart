import '../../domain/entities/stocktake_entities.dart';

class StocktakeItemModel extends StocktakeItemEntity {
  const StocktakeItemModel({
    required super.materialGuid,
    required super.materialCode,
    required super.materialName,
    required super.barCode,
    required super.unit,
    required super.systemQty,
    required super.actualQty,
    required super.unitPrice,
    super.notes,
  });

  factory StocktakeItemModel.fromEntity(StocktakeItemEntity e) =>
      StocktakeItemModel(
        materialGuid: e.materialGuid,
        materialCode: e.materialCode,
        materialName: e.materialName,
        barCode: e.barCode,
        unit: e.unit,
        systemQty: e.systemQty,
        actualQty: e.actualQty,
        unitPrice: e.unitPrice,
        notes: e.notes,
      );

  factory StocktakeItemModel.fromJson(Map<String, dynamic> json) =>
      StocktakeItemModel(
        materialGuid: json['materialGuid']?.toString() ?? '',
        materialCode: json['materialCode']?.toString() ?? '',
        materialName: json['materialName']?.toString() ?? '',
        barCode: json['barCode']?.toString() ?? '',
        unit: json['unit']?.toString() ?? 'قطعة',
        systemQty: (json['systemQty'] as num?)?.toDouble() ?? 0.0,
        actualQty: (json['actualQty'] as num?)?.toDouble() ?? 0.0,
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
        notes: json['notes']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'materialGuid': materialGuid,
        'materialCode': materialCode,
        'materialName': materialName,
        'barCode': barCode,
        'unit': unit,
        'systemQty': systemQty,
        'actualQty': actualQty,
        'unitPrice': unitPrice,
        'notes': notes,
      };
}

class StocktakeSessionModel extends StocktakeSessionEntity {
  const StocktakeSessionModel({
    required super.id,
    required super.sourceKey,
    required super.title,
    required super.warehouseName,
    required super.createdBy,
    required super.notes,
    required super.status,
    required super.syncState,
    required super.accountantNotes,
    required super.createdAtUtc,
    required super.updatedAtUtc,
    super.reviewedAtUtc,
    required super.items,
    super.summaryTotalItems,
    super.summaryDiscrepancyItems,
    super.summaryShortageValue,
    super.summarySurplusValue,
    super.summaryNetVarianceValue,
  });

  factory StocktakeSessionModel.fromEntity(StocktakeSessionEntity e) =>
      StocktakeSessionModel(
        id: e.id,
        sourceKey: e.sourceKey,
        title: e.title,
        warehouseName: e.warehouseName,
        createdBy: e.createdBy,
        notes: e.notes,
        status: e.status,
        syncState: e.syncState,
        accountantNotes: e.accountantNotes,
        createdAtUtc: e.createdAtUtc,
        updatedAtUtc: e.updatedAtUtc,
        reviewedAtUtc: e.reviewedAtUtc,
        items: e.items.map(StocktakeItemModel.fromEntity).toList(),
        summaryTotalItems: e.totalItems,
        summaryDiscrepancyItems: e.discrepancyItems,
        summaryShortageValue: e.shortageValue,
        summarySurplusValue: e.surplusValue,
        summaryNetVarianceValue: e.netVarianceValue,
      );

  factory StocktakeSessionModel.fromJson(
    Map<String, dynamic> json, {
    String? overrideSyncState,
  }) {
    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) => StocktakeItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <StocktakeItemModel>[];

    return StocktakeSessionModel(
      id: json['id']?.toString() ?? '',
      sourceKey: json['sourceKey']?.toString() ?? 'idari',
      title: json['title']?.toString() ?? '',
      warehouseName: json['warehouseName']?.toString() ?? '',
      createdBy: json['createdBy']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      status: json['status']?.toString() ?? 'DRAFT',
      syncState: overrideSyncState ??
          (json['syncState']?.toString() ?? 'SYNCED'),
      accountantNotes: json['accountantNotes']?.toString() ?? '',
      createdAtUtc: json['createdAtUtc']?.toString() ?? '',
      updatedAtUtc: json['updatedAtUtc']?.toString() ?? '',
      reviewedAtUtc: json['reviewedAtUtc']?.toString(),
      items: parsedItems,
      summaryTotalItems: (json['totalItems'] as num?)?.toInt(),
      summaryDiscrepancyItems: (json['discrepancyItems'] as num?)?.toInt(),
      summaryShortageValue: (json['shortageValue'] as num?)?.toDouble(),
      summarySurplusValue: (json['surplusValue'] as num?)?.toDouble(),
      summaryNetVarianceValue: (json['netVarianceValue'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toStorageJson() => {
        'id': id,
        'sourceKey': sourceKey,
        'title': title,
        'warehouseName': warehouseName,
        'createdBy': createdBy,
        'notes': notes,
        'status': status,
        'syncState': syncState,
        'accountantNotes': accountantNotes,
        'createdAtUtc': createdAtUtc,
        'updatedAtUtc': updatedAtUtc,
        'reviewedAtUtc': reviewedAtUtc,
        'totalItems': totalItems,
        'discrepancyItems': discrepancyItems,
        'shortageValue': shortageValue,
        'surplusValue': surplusValue,
        'netVarianceValue': netVarianceValue,
        'items': items
            .map((e) => StocktakeItemModel.fromEntity(e).toJson())
            .toList(),
      };

  Map<String, dynamic> toSubmitRequestJson() => {
        'id': id,
        'title': title,
        'warehouseName': warehouseName,
        'createdBy': createdBy,
        'notes': notes,
        'items': items
            .map((e) => StocktakeItemModel.fromEntity(e).toJson())
            .toList(),
      };
}
