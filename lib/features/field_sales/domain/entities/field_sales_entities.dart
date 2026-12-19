class SalesOrderItemEntity {
  final String materialGuid;
  final String materialCode;
  final String materialName;
  final String unit;
  final double qty;
  final double unitPrice;
  final double discount;
  final String notes;

  const SalesOrderItemEntity({
    required this.materialGuid,
    required this.materialCode,
    required this.materialName,
    required this.unit,
    required this.qty,
    required this.unitPrice,
    this.discount = 0.0,
    this.notes = '',
  });

  double get lineTotal {
    final raw = (qty * unitPrice) - discount;
    return raw < 0 ? 0.0 : double.parse(raw.toStringAsFixed(2));
  }

  SalesOrderItemEntity copyWith({
    double? qty,
    double? unitPrice,
    double? discount,
    String? notes,
  }) {
    return SalesOrderItemEntity(
      materialGuid: materialGuid,
      materialCode: materialCode,
      materialName: materialName,
      unit: unit,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      discount: discount ?? this.discount,
      notes: notes ?? this.notes,
    );
  }
}

class SalesOrderEntity {
  final String id;
  final String sourceKey;
  final int orderNumber;
  final String customerGuid;
  final int customerNumber;
  final String customerName;
  final String customerPhone;
  final String repName;
  final String paymentMethod;
  final String currencyCode;
  final String notes;
  final String status; // DRAFT, PENDING, APPROVED, REJECTED
  final String syncState; // LOCAL_ONLY, PENDING_SYNC, SYNCED
  final String accountantNotes;
  final String createdAtUtc;
  final String updatedAtUtc;
  final String? reviewedAtUtc;
  final List<SalesOrderItemEntity> items;
  final int? summaryTotalItems;
  final double? summarySubtotal;
  final double? summaryTotalDiscount;
  final double? summaryNetTotal;

  const SalesOrderEntity({
    required this.id,
    required this.sourceKey,
    required this.orderNumber,
    required this.customerGuid,
    required this.customerNumber,
    required this.customerName,
    required this.customerPhone,
    required this.repName,
    required this.paymentMethod,
    required this.currencyCode,
    required this.notes,
    required this.status,
    required this.syncState,
    required this.accountantNotes,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.reviewedAtUtc,
    required this.items,
    this.summaryTotalItems,
    this.summarySubtotal,
    this.summaryTotalDiscount,
    this.summaryNetTotal,
  });

  int get totalItems => items.isNotEmpty ? items.length : (summaryTotalItems ?? 0);

  double get subtotal => items.isNotEmpty
      ? double.parse(
          items.fold<double>(0.0, (s, i) => s + (i.qty * i.unitPrice)).toStringAsFixed(2),
        )
      : (summarySubtotal ?? 0.0);

  double get totalDiscount => items.isNotEmpty
      ? double.parse(
          items.fold<double>(0.0, (s, i) => s + i.discount).toStringAsFixed(2),
        )
      : (summaryTotalDiscount ?? 0.0);

  double get netTotal => items.isNotEmpty
      ? double.parse(
          items.fold<double>(0.0, (s, i) => s + i.lineTotal).toStringAsFixed(2),
        )
      : (summaryNetTotal ?? 0.0);

  bool get isSynced => syncState == 'SYNCED';
  bool get isPendingSync => syncState == 'PENDING_SYNC';
  bool get isEditable =>
      status == 'DRAFT' || status == 'REJECTED' || syncState != 'SYNCED';

  SalesOrderEntity copyWith({
    int? orderNumber,
    String? customerGuid,
    int? customerNumber,
    String? customerName,
    String? customerPhone,
    String? repName,
    String? paymentMethod,
    String? currencyCode,
    String? notes,
    String? status,
    String? syncState,
    String? accountantNotes,
    String? updatedAtUtc,
    String? reviewedAtUtc,
    List<SalesOrderItemEntity>? items,
  }) {
    return SalesOrderEntity(
      id: id,
      sourceKey: sourceKey,
      orderNumber: orderNumber ?? this.orderNumber,
      customerGuid: customerGuid ?? this.customerGuid,
      customerNumber: customerNumber ?? this.customerNumber,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      repName: repName ?? this.repName,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      currencyCode: currencyCode ?? this.currencyCode,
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

class CashReceiptEntity {
  final String id;
  final String sourceKey;
  final int receiptNumber;
  final String customerGuid;
  final int customerNumber;
  final String customerName;
  final String customerPhone;
  final String repName;
  final double amount;
  final String currencyCode;
  final String paymentMethod;
  final String referenceNo;
  final String notes;
  final String status; // PENDING, APPROVED, SETTLED, REJECTED
  final String syncState; // PENDING_SYNC, SYNCED
  final String accountantNotes;
  final String createdAtUtc;
  final String updatedAtUtc;
  final String? reviewedAtUtc;
  final String? settledAtUtc;

  const CashReceiptEntity({
    required this.id,
    required this.sourceKey,
    required this.receiptNumber,
    required this.customerGuid,
    required this.customerNumber,
    required this.customerName,
    required this.customerPhone,
    required this.repName,
    required this.amount,
    required this.currencyCode,
    required this.paymentMethod,
    required this.referenceNo,
    required this.notes,
    required this.status,
    required this.syncState,
    required this.accountantNotes,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.reviewedAtUtc,
    this.settledAtUtc,
  });

  bool get isSynced => syncState == 'SYNCED';
  bool get isPendingSync => syncState == 'PENDING_SYNC';
  bool get isSettled => status == 'SETTLED';
}

class RepCustodySummaryEntity {
  final String repName;
  final int pendingReceiptsCount;
  final double pendingCashAmount;
  final int approvedUnsettledCount;
  final double approvedUnsettledAmount;
  final int settledCount;
  final double settledAmount;
  final double totalCashInHand;
  final int pendingOrdersCount;
  final double pendingOrdersTotal;
  final int approvedOrdersCount;
  final double approvedOrdersTotal;

  const RepCustodySummaryEntity({
    required this.repName,
    required this.pendingReceiptsCount,
    required this.pendingCashAmount,
    required this.approvedUnsettledCount,
    required this.approvedUnsettledAmount,
    required this.settledCount,
    required this.settledAmount,
    required this.totalCashInHand,
    required this.pendingOrdersCount,
    required this.pendingOrdersTotal,
    required this.approvedOrdersCount,
    required this.approvedOrdersTotal,
  });
}
