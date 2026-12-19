import '../../domain/entities/field_sales_entities.dart';

class SalesOrderItemModel extends SalesOrderItemEntity {
  const SalesOrderItemModel({
    required super.materialGuid,
    required super.materialCode,
    required super.materialName,
    required super.unit,
    required super.qty,
    required super.unitPrice,
    super.discount,
    super.notes,
  });

  factory SalesOrderItemModel.fromEntity(SalesOrderItemEntity e) =>
      SalesOrderItemModel(
        materialGuid: e.materialGuid,
        materialCode: e.materialCode,
        materialName: e.materialName,
        unit: e.unit,
        qty: e.qty,
        unitPrice: e.unitPrice,
        discount: e.discount,
        notes: e.notes,
      );

  factory SalesOrderItemModel.fromJson(Map<String, dynamic> json) =>
      SalesOrderItemModel(
        materialGuid: json['materialGuid']?.toString() ?? '',
        materialCode: json['materialCode']?.toString() ?? '',
        materialName: json['materialName']?.toString() ?? '',
        unit: json['unit']?.toString() ?? 'قطعة',
        qty: (json['qty'] as num?)?.toDouble() ?? 0.0,
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
        discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
        notes: json['notes']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'materialGuid': materialGuid,
        'materialCode': materialCode,
        'materialName': materialName,
        'unit': unit,
        'qty': qty,
        'unitPrice': unitPrice,
        'discount': discount,
        'notes': notes,
      };
}

class SalesOrderModel extends SalesOrderEntity {
  const SalesOrderModel({
    required super.id,
    required super.sourceKey,
    required super.orderNumber,
    required super.customerGuid,
    required super.customerNumber,
    required super.customerName,
    required super.customerPhone,
    required super.repName,
    required super.paymentMethod,
    required super.currencyCode,
    required super.notes,
    required super.status,
    required super.syncState,
    required super.accountantNotes,
    required super.createdAtUtc,
    required super.updatedAtUtc,
    super.reviewedAtUtc,
    required super.items,
    super.summaryTotalItems,
    super.summarySubtotal,
    super.summaryTotalDiscount,
    super.summaryNetTotal,
  });

  factory SalesOrderModel.fromEntity(SalesOrderEntity e) => SalesOrderModel(
        id: e.id,
        sourceKey: e.sourceKey,
        orderNumber: e.orderNumber,
        customerGuid: e.customerGuid,
        customerNumber: e.customerNumber,
        customerName: e.customerName,
        customerPhone: e.customerPhone,
        repName: e.repName,
        paymentMethod: e.paymentMethod,
        currencyCode: e.currencyCode,
        notes: e.notes,
        status: e.status,
        syncState: e.syncState,
        accountantNotes: e.accountantNotes,
        createdAtUtc: e.createdAtUtc,
        updatedAtUtc: e.updatedAtUtc,
        reviewedAtUtc: e.reviewedAtUtc,
        items: e.items.map(SalesOrderItemModel.fromEntity).toList(),
        summaryTotalItems: e.totalItems,
        summarySubtotal: e.subtotal,
        summaryTotalDiscount: e.totalDiscount,
        summaryNetTotal: e.netTotal,
      );

  factory SalesOrderModel.fromJson(
    Map<String, dynamic> json, {
    String? overrideSyncState,
  }) {
    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map(
              (e) => SalesOrderItemModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList()
        : <SalesOrderItemModel>[];

    return SalesOrderModel(
      id: json['id']?.toString() ?? '',
      sourceKey: json['sourceKey']?.toString() ?? 'idari',
      orderNumber: (json['orderNumber'] as num?)?.toInt() ?? 0,
      customerGuid: json['customerGuid']?.toString() ?? '',
      customerNumber: (json['customerNumber'] as num?)?.toInt() ?? 0,
      customerName: json['customerName']?.toString() ?? '',
      customerPhone: json['customerPhone']?.toString() ?? '',
      repName: json['repName']?.toString() ?? '',
      paymentMethod: json['paymentMethod']?.toString() ?? 'نقدي',
      currencyCode: json['currencyCode']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      status: json['status']?.toString() ?? 'DRAFT',
      syncState:
          overrideSyncState ?? (json['syncState']?.toString() ?? 'SYNCED'),
      accountantNotes: json['accountantNotes']?.toString() ?? '',
      createdAtUtc: json['createdAtUtc']?.toString() ?? '',
      updatedAtUtc: json['updatedAtUtc']?.toString() ?? '',
      reviewedAtUtc: json['reviewedAtUtc']?.toString(),
      items: parsedItems,
      summaryTotalItems: (json['totalItems'] as num?)?.toInt(),
      summarySubtotal: (json['subtotal'] as num?)?.toDouble(),
      summaryTotalDiscount: (json['totalDiscount'] as num?)?.toDouble(),
      summaryNetTotal: (json['netTotal'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toStorageJson() => {
        'id': id,
        'sourceKey': sourceKey,
        'orderNumber': orderNumber,
        'customerGuid': customerGuid,
        'customerNumber': customerNumber,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'repName': repName,
        'paymentMethod': paymentMethod,
        'currencyCode': currencyCode,
        'notes': notes,
        'status': status,
        'syncState': syncState,
        'accountantNotes': accountantNotes,
        'createdAtUtc': createdAtUtc,
        'updatedAtUtc': updatedAtUtc,
        'reviewedAtUtc': reviewedAtUtc,
        'totalItems': totalItems,
        'subtotal': subtotal,
        'totalDiscount': totalDiscount,
        'netTotal': netTotal,
        'items':
            items.map((e) => SalesOrderItemModel.fromEntity(e).toJson()).toList(),
      };

  Map<String, dynamic> toSubmitRequestJson() => {
        'id': id,
        'customerGuid': customerGuid,
        'customerNumber': customerNumber,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'repName': repName,
        'paymentMethod': paymentMethod,
        'currencyCode': currencyCode,
        'notes': notes,
        'items':
            items.map((e) => SalesOrderItemModel.fromEntity(e).toJson()).toList(),
      };
}

class CashReceiptModel extends CashReceiptEntity {
  const CashReceiptModel({
    required super.id,
    required super.sourceKey,
    required super.receiptNumber,
    required super.customerGuid,
    required super.customerNumber,
    required super.customerName,
    required super.customerPhone,
    required super.repName,
    required super.amount,
    required super.currencyCode,
    required super.paymentMethod,
    required super.referenceNo,
    required super.notes,
    required super.status,
    required super.syncState,
    required super.accountantNotes,
    required super.createdAtUtc,
    required super.updatedAtUtc,
    super.reviewedAtUtc,
    super.settledAtUtc,
  });

  factory CashReceiptModel.fromEntity(CashReceiptEntity e) => CashReceiptModel(
        id: e.id,
        sourceKey: e.sourceKey,
        receiptNumber: e.receiptNumber,
        customerGuid: e.customerGuid,
        customerNumber: e.customerNumber,
        customerName: e.customerName,
        customerPhone: e.customerPhone,
        repName: e.repName,
        amount: e.amount,
        currencyCode: e.currencyCode,
        paymentMethod: e.paymentMethod,
        referenceNo: e.referenceNo,
        notes: e.notes,
        status: e.status,
        syncState: e.syncState,
        accountantNotes: e.accountantNotes,
        createdAtUtc: e.createdAtUtc,
        updatedAtUtc: e.updatedAtUtc,
        reviewedAtUtc: e.reviewedAtUtc,
        settledAtUtc: e.settledAtUtc,
      );

  factory CashReceiptModel.fromJson(
    Map<String, dynamic> json, {
    String? overrideSyncState,
  }) =>
      CashReceiptModel(
        id: json['id']?.toString() ?? '',
        sourceKey: json['sourceKey']?.toString() ?? 'idari',
        receiptNumber: (json['receiptNumber'] as num?)?.toInt() ?? 0,
        customerGuid: json['customerGuid']?.toString() ?? '',
        customerNumber: (json['customerNumber'] as num?)?.toInt() ?? 0,
        customerName: json['customerName']?.toString() ?? '',
        customerPhone: json['customerPhone']?.toString() ?? '',
        repName: json['repName']?.toString() ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        currencyCode: json['currencyCode']?.toString() ?? '',
        paymentMethod: json['paymentMethod']?.toString() ?? 'نقدي',
        referenceNo: json['referenceNo']?.toString() ?? '',
        notes: json['notes']?.toString() ?? '',
        status: json['status']?.toString() ?? 'PENDING',
        syncState:
            overrideSyncState ?? (json['syncState']?.toString() ?? 'SYNCED'),
        accountantNotes: json['accountantNotes']?.toString() ?? '',
        createdAtUtc: json['createdAtUtc']?.toString() ?? '',
        updatedAtUtc: json['updatedAtUtc']?.toString() ?? '',
        reviewedAtUtc: json['reviewedAtUtc']?.toString(),
        settledAtUtc: json['settledAtUtc']?.toString(),
      );

  Map<String, dynamic> toStorageJson() => {
        'id': id,
        'sourceKey': sourceKey,
        'receiptNumber': receiptNumber,
        'customerGuid': customerGuid,
        'customerNumber': customerNumber,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'repName': repName,
        'amount': amount,
        'currencyCode': currencyCode,
        'paymentMethod': paymentMethod,
        'referenceNo': referenceNo,
        'notes': notes,
        'status': status,
        'syncState': syncState,
        'accountantNotes': accountantNotes,
        'createdAtUtc': createdAtUtc,
        'updatedAtUtc': updatedAtUtc,
        'reviewedAtUtc': reviewedAtUtc,
        'settledAtUtc': settledAtUtc,
      };

  Map<String, dynamic> toSubmitRequestJson() => {
        'id': id,
        'customerGuid': customerGuid,
        'customerNumber': customerNumber,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'repName': repName,
        'amount': amount,
        'currencyCode': currencyCode,
        'paymentMethod': paymentMethod,
        'referenceNo': referenceNo,
        'notes': notes,
      };
}

class RepCustodySummaryModel extends RepCustodySummaryEntity {
  const RepCustodySummaryModel({
    required super.repName,
    required super.pendingReceiptsCount,
    required super.pendingCashAmount,
    required super.approvedUnsettledCount,
    required super.approvedUnsettledAmount,
    required super.settledCount,
    required super.settledAmount,
    required super.totalCashInHand,
    required super.pendingOrdersCount,
    required super.pendingOrdersTotal,
    required super.approvedOrdersCount,
    required super.approvedOrdersTotal,
  });

  factory RepCustodySummaryModel.fromJson(Map<String, dynamic> json) =>
      RepCustodySummaryModel(
        repName: json['repName']?.toString() ?? '',
        pendingReceiptsCount:
            (json['pendingReceiptsCount'] as num?)?.toInt() ?? 0,
        pendingCashAmount:
            (json['pendingCashAmount'] as num?)?.toDouble() ?? 0.0,
        approvedUnsettledCount:
            (json['approvedUnsettledCount'] as num?)?.toInt() ?? 0,
        approvedUnsettledAmount:
            (json['approvedUnsettledAmount'] as num?)?.toDouble() ?? 0.0,
        settledCount: (json['settledCount'] as num?)?.toInt() ?? 0,
        settledAmount: (json['settledAmount'] as num?)?.toDouble() ?? 0.0,
        totalCashInHand: (json['totalCashInHand'] as num?)?.toDouble() ?? 0.0,
        pendingOrdersCount: (json['pendingOrdersCount'] as num?)?.toInt() ?? 0,
        pendingOrdersTotal:
            (json['pendingOrdersTotal'] as num?)?.toDouble() ?? 0.0,
        approvedOrdersCount:
            (json['approvedOrdersCount'] as num?)?.toInt() ?? 0,
        approvedOrdersTotal:
            (json['approvedOrdersTotal'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'repName': repName,
        'pendingReceiptsCount': pendingReceiptsCount,
        'pendingCashAmount': pendingCashAmount,
        'approvedUnsettledCount': approvedUnsettledCount,
        'approvedUnsettledAmount': approvedUnsettledAmount,
        'settledCount': settledCount,
        'settledAmount': settledAmount,
        'totalCashInHand': totalCashInHand,
        'pendingOrdersCount': pendingOrdersCount,
        'pendingOrdersTotal': pendingOrdersTotal,
        'approvedOrdersCount': approvedOrdersCount,
        'approvedOrdersTotal': approvedOrdersTotal,
      };
}
