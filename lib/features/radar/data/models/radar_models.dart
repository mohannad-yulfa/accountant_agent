import '../../domain/entities/radar_entities.dart';

class RadarThresholdsModel extends RadarThresholdsEntity {
  const RadarThresholdsModel({
    required super.highDiscountPercent,
    required super.unpostedHours,
    required super.stagnantDebtDays,
    required super.minStagnantBalance,
  });

  factory RadarThresholdsModel.fromJson(Map<String, dynamic> json) =>
      RadarThresholdsModel(
        highDiscountPercent:
            (json['highDiscountPercent'] as num?)?.toDouble() ?? 10.0,
        unpostedHours: (json['unpostedHours'] as num?)?.toInt() ?? 24,
        stagnantDebtDays: (json['stagnantDebtDays'] as num?)?.toInt() ?? 30,
        minStagnantBalance:
            (json['minStagnantBalance'] as num?)?.toDouble() ?? 1.0,
      );

  Map<String, dynamic> toJson() => {
        'highDiscountPercent': highDiscountPercent,
        'unpostedHours': unpostedHours,
        'stagnantDebtDays': stagnantDebtDays,
        'minStagnantBalance': minStagnantBalance,
      };
}

class RadarSummaryModel extends RadarSummaryEntity {
  const RadarSummaryModel({
    required super.totalAlerts,
    required super.criticalAlerts,
    required super.lossInvoicesCount,
    required super.highDiscountInvoicesCount,
    required super.unpostedInvoicesCount,
    required super.stagnantDebtCustomersCount,
    required super.totalLossAmount,
    required super.totalHighDiscountAmount,
    required super.totalUnpostedAmount,
    required super.totalStagnantDebtAmount,
  });

  factory RadarSummaryModel.fromJson(Map<String, dynamic> json) =>
      RadarSummaryModel(
        totalAlerts: (json['totalAlerts'] as num?)?.toInt() ?? 0,
        criticalAlerts: (json['criticalAlerts'] as num?)?.toInt() ?? 0,
        lossInvoicesCount: (json['lossInvoicesCount'] as num?)?.toInt() ?? 0,
        highDiscountInvoicesCount:
            (json['highDiscountInvoicesCount'] as num?)?.toInt() ?? 0,
        unpostedInvoicesCount:
            (json['unpostedInvoicesCount'] as num?)?.toInt() ?? 0,
        stagnantDebtCustomersCount:
            (json['stagnantDebtCustomersCount'] as num?)?.toInt() ?? 0,
        totalLossAmount: (json['totalLossAmount'] as num?)?.toDouble() ?? 0.0,
        totalHighDiscountAmount:
            (json['totalHighDiscountAmount'] as num?)?.toDouble() ?? 0.0,
        totalUnpostedAmount:
            (json['totalUnpostedAmount'] as num?)?.toDouble() ?? 0.0,
        totalStagnantDebtAmount:
            (json['totalStagnantDebtAmount'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'totalAlerts': totalAlerts,
        'criticalAlerts': criticalAlerts,
        'lossInvoicesCount': lossInvoicesCount,
        'highDiscountInvoicesCount': highDiscountInvoicesCount,
        'unpostedInvoicesCount': unpostedInvoicesCount,
        'stagnantDebtCustomersCount': stagnantDebtCustomersCount,
        'totalLossAmount': totalLossAmount,
        'totalHighDiscountAmount': totalHighDiscountAmount,
        'totalUnpostedAmount': totalUnpostedAmount,
        'totalStagnantDebtAmount': totalStagnantDebtAmount,
      };
}

class RiskyInvoiceAlertModel extends RiskyInvoiceAlertEntity {
  const RiskyInvoiceAlertModel({
    required super.invoiceGuid,
    required super.invoiceNumber,
    required super.invoiceType,
    required super.customerName,
    required super.invoiceDate,
    required super.netTotal,
    required super.totalDiscount,
    required super.discountPercent,
    required super.profits,
    required super.paymentMethod,
    required super.currencyCode,
    required super.isPosted,
    required super.alertType,
    required super.severity,
    required super.reason,
  });

  factory RiskyInvoiceAlertModel.fromJson(Map<String, dynamic> json) =>
      RiskyInvoiceAlertModel(
        invoiceGuid: json['invoiceGuid']?.toString() ?? '',
        invoiceNumber: (json['invoiceNumber'] as num?)?.toInt() ?? 0,
        invoiceType: json['invoiceType']?.toString() ?? 'فاتورة',
        customerName: json['customerName']?.toString() ?? '',
        invoiceDate: json['invoiceDate']?.toString(),
        netTotal: (json['netTotal'] as num?)?.toDouble() ?? 0.0,
        totalDiscount: (json['totalDiscount'] as num?)?.toDouble() ?? 0.0,
        discountPercent: (json['discountPercent'] as num?)?.toDouble() ?? 0.0,
        profits: (json['profits'] as num?)?.toDouble() ?? 0.0,
        paymentMethod: json['paymentMethod']?.toString() ?? 'نقدي',
        currencyCode: json['currencyCode']?.toString() ?? '',
        isPosted: (json['isPosted'] as num?)?.toInt() ?? 0,
        alertType: json['alertType']?.toString() ?? '',
        severity: json['severity']?.toString() ?? 'WARNING',
        reason: json['reason']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'invoiceGuid': invoiceGuid,
        'invoiceNumber': invoiceNumber,
        'invoiceType': invoiceType,
        'customerName': customerName,
        'invoiceDate': invoiceDate,
        'netTotal': netTotal,
        'totalDiscount': totalDiscount,
        'discountPercent': discountPercent,
        'profits': profits,
        'paymentMethod': paymentMethod,
        'currencyCode': currencyCode,
        'isPosted': isPosted,
        'alertType': alertType,
        'severity': severity,
        'reason': reason,
      };
}

class StagnantDebtAlertModel extends StagnantDebtAlertEntity {
  const StagnantDebtAlertModel({
    required super.customerGuid,
    required super.customerNumber,
    required super.customerName,
    required super.phone,
    required super.currentBalance,
    required super.lastPaymentDate,
    required super.lastActivityDate,
    required super.daysSinceLastPayment,
    required super.neverPaid,
    required super.severity,
    required super.reason,
  });

  factory StagnantDebtAlertModel.fromJson(Map<String, dynamic> json) =>
      StagnantDebtAlertModel(
        customerGuid: json['customerGuid']?.toString() ?? '',
        customerNumber: (json['customerNumber'] as num?)?.toInt() ?? 0,
        customerName: json['customerName']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0.0,
        lastPaymentDate: json['lastPaymentDate']?.toString(),
        lastActivityDate: json['lastActivityDate']?.toString(),
        daysSinceLastPayment:
            (json['daysSinceLastPayment'] as num?)?.toInt() ?? 0,
        neverPaid: json['neverPaid'] == true,
        severity: json['severity']?.toString() ?? 'WARNING',
        reason: json['reason']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'customerGuid': customerGuid,
        'customerNumber': customerNumber,
        'customerName': customerName,
        'phone': phone,
        'currentBalance': currentBalance,
        'lastPaymentDate': lastPaymentDate,
        'lastActivityDate': lastActivityDate,
        'daysSinceLastPayment': daysSinceLastPayment,
        'neverPaid': neverPaid,
        'severity': severity,
        'reason': reason,
      };
}

class RadarReportModel extends RadarReportEntity {
  const RadarReportModel({
    required super.sourceKey,
    required super.databaseName,
    required super.generatedAtUtc,
    required super.thresholds,
    required super.summary,
    required super.lossInvoices,
    required super.highDiscountInvoices,
    required super.unpostedInvoices,
    required super.stagnantCustomers,
  });

  factory RadarReportModel.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(
      dynamic raw,
      T Function(Map<String, dynamic>) mapper,
    ) {
      if (raw is! List) return [];
      return raw
          .whereType<Map>()
          .map((e) => mapper(Map<String, dynamic>.from(e)))
          .toList();
    }

    return RadarReportModel(
      sourceKey: json['sourceKey']?.toString() ?? '',
      databaseName: json['databaseName']?.toString() ?? '',
      generatedAtUtc: json['generatedAtUtc']?.toString() ?? '',
      thresholds: json['thresholds'] is Map
          ? RadarThresholdsModel.fromJson(
              Map<String, dynamic>.from(json['thresholds'] as Map),
            )
          : const RadarThresholdsModel(
              highDiscountPercent: 10.0,
              unpostedHours: 24,
              stagnantDebtDays: 30,
              minStagnantBalance: 1.0,
            ),
      summary: json['summary'] is Map
          ? RadarSummaryModel.fromJson(
              Map<String, dynamic>.from(json['summary'] as Map),
            )
          : const RadarSummaryModel(
              totalAlerts: 0,
              criticalAlerts: 0,
              lossInvoicesCount: 0,
              highDiscountInvoicesCount: 0,
              unpostedInvoicesCount: 0,
              stagnantDebtCustomersCount: 0,
              totalLossAmount: 0,
              totalHighDiscountAmount: 0,
              totalUnpostedAmount: 0,
              totalStagnantDebtAmount: 0,
            ),
      lossInvoices: parseList(
        json['lossInvoices'],
        RiskyInvoiceAlertModel.fromJson,
      ),
      highDiscountInvoices: parseList(
        json['highDiscountInvoices'],
        RiskyInvoiceAlertModel.fromJson,
      ),
      unpostedInvoices: parseList(
        json['unpostedInvoices'],
        RiskyInvoiceAlertModel.fromJson,
      ),
      stagnantCustomers: parseList(
        json['stagnantCustomers'],
        StagnantDebtAlertModel.fromJson,
      ),
    );
  }

  static Map<String, dynamic> _riskyToJson(RiskyInvoiceAlertEntity e) => {
        'invoiceGuid': e.invoiceGuid,
        'invoiceNumber': e.invoiceNumber,
        'invoiceType': e.invoiceType,
        'customerName': e.customerName,
        'invoiceDate': e.invoiceDate,
        'netTotal': e.netTotal,
        'totalDiscount': e.totalDiscount,
        'discountPercent': e.discountPercent,
        'profits': e.profits,
        'paymentMethod': e.paymentMethod,
        'currencyCode': e.currencyCode,
        'isPosted': e.isPosted,
        'alertType': e.alertType,
        'severity': e.severity,
        'reason': e.reason,
      };

  static Map<String, dynamic> _stagnantToJson(StagnantDebtAlertEntity e) => {
        'customerGuid': e.customerGuid,
        'customerNumber': e.customerNumber,
        'customerName': e.customerName,
        'phone': e.phone,
        'currentBalance': e.currentBalance,
        'lastPaymentDate': e.lastPaymentDate,
        'lastActivityDate': e.lastActivityDate,
        'daysSinceLastPayment': e.daysSinceLastPayment,
        'neverPaid': e.neverPaid,
        'severity': e.severity,
        'reason': e.reason,
      };

  Map<String, dynamic> toJson() => {
        'sourceKey': sourceKey,
        'databaseName': databaseName,
        'generatedAtUtc': generatedAtUtc,
        'thresholds': {
          'highDiscountPercent': thresholds.highDiscountPercent,
          'unpostedHours': thresholds.unpostedHours,
          'stagnantDebtDays': thresholds.stagnantDebtDays,
          'minStagnantBalance': thresholds.minStagnantBalance,
        },
        'summary': {
          'totalAlerts': summary.totalAlerts,
          'criticalAlerts': summary.criticalAlerts,
          'lossInvoicesCount': summary.lossInvoicesCount,
          'highDiscountInvoicesCount': summary.highDiscountInvoicesCount,
          'unpostedInvoicesCount': summary.unpostedInvoicesCount,
          'stagnantDebtCustomersCount': summary.stagnantDebtCustomersCount,
          'totalLossAmount': summary.totalLossAmount,
          'totalHighDiscountAmount': summary.totalHighDiscountAmount,
          'totalUnpostedAmount': summary.totalUnpostedAmount,
          'totalStagnantDebtAmount': summary.totalStagnantDebtAmount,
        },
        'lossInvoices': lossInvoices.map(_riskyToJson).toList(),
        'highDiscountInvoices': highDiscountInvoices.map(_riskyToJson).toList(),
        'unpostedInvoices': unpostedInvoices.map(_riskyToJson).toList(),
        'stagnantCustomers': stagnantCustomers.map(_stagnantToJson).toList(),
      };
}
