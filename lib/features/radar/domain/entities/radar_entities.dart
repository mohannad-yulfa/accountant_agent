class RadarThresholdsEntity {
  final double highDiscountPercent;
  final int unpostedHours;
  final int stagnantDebtDays;
  final double minStagnantBalance;

  const RadarThresholdsEntity({
    required this.highDiscountPercent,
    required this.unpostedHours,
    required this.stagnantDebtDays,
    required this.minStagnantBalance,
  });
}

class RadarSummaryEntity {
  final int totalAlerts;
  final int criticalAlerts;
  final int lossInvoicesCount;
  final int highDiscountInvoicesCount;
  final int unpostedInvoicesCount;
  final int stagnantDebtCustomersCount;
  final double totalLossAmount;
  final double totalHighDiscountAmount;
  final double totalUnpostedAmount;
  final double totalStagnantDebtAmount;

  const RadarSummaryEntity({
    required this.totalAlerts,
    required this.criticalAlerts,
    required this.lossInvoicesCount,
    required this.highDiscountInvoicesCount,
    required this.unpostedInvoicesCount,
    required this.stagnantDebtCustomersCount,
    required this.totalLossAmount,
    required this.totalHighDiscountAmount,
    required this.totalUnpostedAmount,
    required this.totalStagnantDebtAmount,
  });
}

class RiskyInvoiceAlertEntity {
  final String invoiceGuid;
  final int invoiceNumber;
  final String invoiceType;
  final String customerName;
  final String? invoiceDate;
  final double netTotal;
  final double totalDiscount;
  final double discountPercent;
  final double profits;
  final String paymentMethod;
  final String currencyCode;
  final int isPosted;
  final String alertType;
  final String severity;
  final String reason;

  const RiskyInvoiceAlertEntity({
    required this.invoiceGuid,
    required this.invoiceNumber,
    required this.invoiceType,
    required this.customerName,
    required this.invoiceDate,
    required this.netTotal,
    required this.totalDiscount,
    required this.discountPercent,
    required this.profits,
    required this.paymentMethod,
    required this.currencyCode,
    required this.isPosted,
    required this.alertType,
    required this.severity,
    required this.reason,
  });

  bool get isCritical => severity.toUpperCase() == 'CRITICAL';
}

class StagnantDebtAlertEntity {
  final String customerGuid;
  final int customerNumber;
  final String customerName;
  final String phone;
  final double currentBalance;
  final String? lastPaymentDate;
  final String? lastActivityDate;
  final int daysSinceLastPayment;
  final bool neverPaid;
  final String severity;
  final String reason;

  const StagnantDebtAlertEntity({
    required this.customerGuid,
    required this.customerNumber,
    required this.customerName,
    required this.phone,
    required this.currentBalance,
    required this.lastPaymentDate,
    required this.lastActivityDate,
    required this.daysSinceLastPayment,
    required this.neverPaid,
    required this.severity,
    required this.reason,
  });

  bool get isCritical => severity.toUpperCase() == 'CRITICAL';
}

class RadarReportEntity {
  final String sourceKey;
  final String databaseName;
  final String generatedAtUtc;
  final RadarThresholdsEntity thresholds;
  final RadarSummaryEntity summary;
  final List<RiskyInvoiceAlertEntity> lossInvoices;
  final List<RiskyInvoiceAlertEntity> highDiscountInvoices;
  final List<RiskyInvoiceAlertEntity> unpostedInvoices;
  final List<StagnantDebtAlertEntity> stagnantCustomers;

  const RadarReportEntity({
    required this.sourceKey,
    required this.databaseName,
    required this.generatedAtUtc,
    required this.thresholds,
    required this.summary,
    required this.lossInvoices,
    required this.highDiscountInvoices,
    required this.unpostedInvoices,
    required this.stagnantCustomers,
  });
}
