import '../../domain/entities/invoice_entities.dart';

class InvoiceSummaryModel extends InvoiceSummaryEntity {
  const InvoiceSummaryModel({
    required super.guid,
    required super.invoiceNumber,
    required super.invoiceType,
    required super.customerName,
    required super.invoiceDate,
    required super.netTotal,
    required super.totalDiscount,
    required super.profits,
    required super.paymentMethod,
    required super.currencyCode,
    required super.isPosted,
  });

  factory InvoiceSummaryModel.fromJson(Map<String, dynamic> json) =>
      InvoiceSummaryModel(
        guid: json['guid']?.toString() ?? '',
        invoiceNumber: (json['invoiceNumber'] as num?)?.toInt() ?? 0,
        invoiceType: json['invoiceType']?.toString() ?? 'فاتورة',
        customerName: json['customerName']?.toString() ?? 'زبون نقدي',
        invoiceDate: json['invoiceDate']?.toString(),
        netTotal: (json['netTotal'] as num?)?.toDouble() ?? 0.0,
        totalDiscount: (json['totalDiscount'] as num?)?.toDouble() ?? 0.0,
        profits: (json['profits'] as num?)?.toDouble() ?? 0.0,
        paymentMethod: json['paymentMethod']?.toString() ?? 'نقدي',
        currencyCode: json['currencyCode']?.toString() ?? '',
        isPosted: (json['isPosted'] as num?)?.toInt() ?? 0,
      );
}

class InvoiceItemModel extends InvoiceItemEntity {
  const InvoiceItemModel({
    required super.lineGuid,
    required super.materialCode,
    required super.materialName,
    required super.unit,
    required super.storeName,
    required super.qty,
    required super.unitPrice,
    required super.discount,
    required super.extra,
    required super.vat,
    required super.profits,
    required super.lineTotal,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) =>
      InvoiceItemModel(
        lineGuid: json['lineGuid']?.toString() ?? '',
        materialCode: json['materialCode']?.toString() ?? '',
        materialName: json['materialName']?.toString() ?? '',
        unit: json['unit']?.toString() ?? '',
        storeName: json['storeName']?.toString() ?? '',
        qty: (json['qty'] as num?)?.toDouble() ?? 0.0,
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
        discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
        extra: (json['extra'] as num?)?.toDouble() ?? 0.0,
        vat: (json['vat'] as num?)?.toDouble() ?? 0.0,
        profits: (json['profits'] as num?)?.toDouble() ?? 0.0,
        lineTotal: (json['lineTotal'] as num?)?.toDouble() ?? 0.0,
      );
}
