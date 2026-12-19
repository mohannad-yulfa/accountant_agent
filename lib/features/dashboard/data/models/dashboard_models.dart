import '../../domain/entities/dashboard_entities.dart';

class HealthModel extends HealthEntity {
  const HealthModel({
    required super.status,
    required super.databaseName,
    required super.serverTime,
  });

  factory HealthModel.fromJson(Map<String, dynamic> json) => HealthModel(
        status: json['status']?.toString() ?? 'UNKNOWN',
        databaseName: json['databaseName']?.toString() ?? '',
        serverTime: json['serverTime']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'status': status,
        'databaseName': databaseName,
        'serverTime': serverTime,
      };
}

class DashboardSummaryModel extends DashboardSummaryEntity {
  const DashboardSummaryModel({
    required super.totalMaterials,
    required super.lowStockCount,
    required super.totalCustomers,
    required super.todaySalesTotal,
    required super.totalCustomersReceivables,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) =>
      DashboardSummaryModel(
        totalMaterials: (json['totalMaterials'] as num?)?.toInt() ?? 0,
        lowStockCount:
            ((json['lowStockCount'] ?? json['lowStockMaterialsCount']) as num?)
                    ?.toInt() ??
                0,
        totalCustomers: (json['totalCustomers'] as num?)?.toInt() ?? 0,
        todaySalesTotal: (json['todaySalesTotal'] as num?)?.toDouble() ?? 0.0,
        totalCustomersReceivables:
            (json['totalCustomersReceivables'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'totalMaterials': totalMaterials,
        'lowStockCount': lowStockCount,
        'totalCustomers': totalCustomers,
        'todaySalesTotal': todaySalesTotal,
        'totalCustomersReceivables': totalCustomersReceivables,
      };
}

class TimeSeriesPointModel extends TimeSeriesPointEntity {
  const TimeSeriesPointModel({
    required super.label,
    required super.salesTotal,
    required super.profitsTotal,
    required super.invoiceCount,
  });

  factory TimeSeriesPointModel.fromJson(Map<String, dynamic> json) =>
      TimeSeriesPointModel(
        label: json['label']?.toString() ?? '',
        salesTotal: (json['salesTotal'] as num?)?.toDouble() ?? 0.0,
        profitsTotal: (json['profitsTotal'] as num?)?.toDouble() ?? 0.0,
        invoiceCount: (json['invoiceCount'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'label': label,
        'salesTotal': salesTotal,
        'profitsTotal': profitsTotal,
        'invoiceCount': invoiceCount,
      };
}

class CategoryMetricModel extends CategoryMetricEntity {
  const CategoryMetricModel({
    required super.label,
    required super.value,
    required super.count,
    required super.percentage,
  });

  factory CategoryMetricModel.fromJson(Map<String, dynamic> json) =>
      CategoryMetricModel(
        label: json['label']?.toString() ?? '',
        value: (json['value'] as num?)?.toDouble() ?? 0.0,
        count: (json['count'] as num?)?.toInt() ?? 0,
        percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'label': label,
        'value': value,
        'count': count,
        'percentage': percentage,
      };
}

class TopEntityMetricModel extends TopEntityMetricEntity {
  const TopEntityMetricModel({
    required super.guid,
    required super.name,
    required super.value,
    required super.secondaryValue,
  });

  factory TopEntityMetricModel.fromJson(Map<String, dynamic> json) =>
      TopEntityMetricModel(
        guid: json['guid']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        value: (json['value'] as num?)?.toDouble() ?? 0.0,
        secondaryValue: (json['secondaryValue'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'guid': guid,
        'name': name,
        'value': value,
        'secondaryValue': secondaryValue,
      };
}

class StockHealthModel extends StockHealthEntity {
  const StockHealthModel({
    required super.healthyCount,
    required super.lowStockCount,
    required super.outOfStockCount,
    required super.totalInventoryValue,
  });

  factory StockHealthModel.fromJson(Map<String, dynamic> json) =>
      StockHealthModel(
        healthyCount: (json['healthyCount'] as num?)?.toInt() ?? 0,
        lowStockCount: (json['lowStockCount'] as num?)?.toInt() ?? 0,
        outOfStockCount: (json['outOfStockCount'] as num?)?.toInt() ?? 0,
        totalInventoryValue:
            (json['totalInventoryValue'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toJson() => {
        'healthyCount': healthyCount,
        'lowStockCount': lowStockCount,
        'outOfStockCount': outOfStockCount,
        'totalInventoryValue': totalInventoryValue,
      };
}

class DashboardAnalyticsModel extends DashboardAnalyticsEntity {
  const DashboardAnalyticsModel({
    required super.salesTrend,
    required super.paymentMethodBreakdown,
    required super.invoiceTypeBreakdown,
    required super.topCustomersByBalance,
    required super.materialsByGroup,
    required super.stockHealth,
  });

  factory DashboardAnalyticsModel.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(dynamic raw, T Function(Map<String, dynamic>) mapper) {
      if (raw is! List) return [];
      return raw
          .map((e) => mapper(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    return DashboardAnalyticsModel(
      salesTrend: parseList(json['salesTrend'], TimeSeriesPointModel.fromJson),
      paymentMethodBreakdown: parseList(
          json['paymentMethodBreakdown'], CategoryMetricModel.fromJson),
      invoiceTypeBreakdown: parseList(
          json['invoiceTypeBreakdown'], CategoryMetricModel.fromJson),
      topCustomersByBalance: parseList(
          json['topCustomersByBalance'], TopEntityMetricModel.fromJson),
      materialsByGroup:
          parseList(json['materialsByGroup'], CategoryMetricModel.fromJson),
      stockHealth: json['stockHealth'] is Map
          ? StockHealthModel.fromJson(
              Map<String, dynamic>.from(json['stockHealth'] as Map))
          : const StockHealthModel(
              healthyCount: 0,
              lowStockCount: 0,
              outOfStockCount: 0,
              totalInventoryValue: 0,
            ),
    );
  }

  Map<String, dynamic> toJson() => {
        'salesTrend': salesTrend
            .map((e) => {
                  'label': e.label,
                  'salesTotal': e.salesTotal,
                  'profitsTotal': e.profitsTotal,
                  'invoiceCount': e.invoiceCount,
                })
            .toList(),
        'paymentMethodBreakdown': paymentMethodBreakdown
            .map((e) => {
                  'label': e.label,
                  'value': e.value,
                  'count': e.count,
                  'percentage': e.percentage,
                })
            .toList(),
        'invoiceTypeBreakdown': invoiceTypeBreakdown
            .map((e) => {
                  'label': e.label,
                  'value': e.value,
                  'count': e.count,
                  'percentage': e.percentage,
                })
            .toList(),
        'topCustomersByBalance': topCustomersByBalance
            .map((e) => {
                  'guid': e.guid,
                  'name': e.name,
                  'value': e.value,
                  'secondaryValue': e.secondaryValue,
                })
            .toList(),
        'materialsByGroup': materialsByGroup
            .map((e) => {
                  'label': e.label,
                  'value': e.value,
                  'count': e.count,
                  'percentage': e.percentage,
                })
            .toList(),
        'stockHealth': {
          'healthyCount': stockHealth.healthyCount,
          'lowStockCount': stockHealth.lowStockCount,
          'outOfStockCount': stockHealth.outOfStockCount,
          'totalInventoryValue': stockHealth.totalInventoryValue,
        },
      };
}
