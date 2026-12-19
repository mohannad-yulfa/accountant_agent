class InvoiceSummaryEntity {
  final String guid;
  final int invoiceNumber;
  final String invoiceType;
  final String customerName;
  final String? invoiceDate;
  final double netTotal;
  final double totalDiscount;
  final double profits;
  final String paymentMethod;
  final String currencyCode;
  final int isPosted;

  const InvoiceSummaryEntity({
    required this.guid,
    required this.invoiceNumber,
    required this.invoiceType,
    required this.customerName,
    required this.invoiceDate,
    required this.netTotal,
    required this.totalDiscount,
    required this.profits,
    required this.paymentMethod,
    required this.currencyCode,
    required this.isPosted,
  });

  bool get isCreditPayment => paymentMethod == 'آجل';
}

class InvoiceItemEntity {
  final String lineGuid;
  final String materialCode;
  final String materialName;
  final String unit;
  final String storeName;
  final double qty;
  final double unitPrice;
  final double discount;
  final double extra;
  final double vat;
  final double profits;
  final double lineTotal;

  const InvoiceItemEntity({
    required this.lineGuid,
    required this.materialCode,
    required this.materialName,
    required this.unit,
    required this.storeName,
    required this.qty,
    required this.unitPrice,
    required this.discount,
    required this.extra,
    required this.vat,
    required this.profits,
    required this.lineTotal,
  });
}
