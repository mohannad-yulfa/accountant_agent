class HealthEntity {
  final String status;
  final String databaseName;
  final String serverTime;

  const HealthEntity({
    required this.status,
    required this.databaseName,
    required this.serverTime,
  });

  bool get isUp => status.toUpperCase() == 'UP';
}

class DashboardSummaryEntity {
  final int totalMaterials;
  final int lowStockCount;
  final int totalCustomers;
  final double todaySalesTotal;
  final double totalCustomersReceivables;

  const DashboardSummaryEntity({
    required this.totalMaterials,
    required this.lowStockCount,
    required this.totalCustomers,
    required this.todaySalesTotal,
    required this.totalCustomersReceivables,
  });
}

class TimeSeriesPointEntity {
  final String label;
  final double salesTotal;
  final double profitsTotal;
  final int invoiceCount;

  const TimeSeriesPointEntity({
    required this.label,
    required this.salesTotal,
    required this.profitsTotal,
    required this.invoiceCount,
  });
}

class CategoryMetricEntity {
  final String label;
  final double value;
  final int count;
  final double percentage;

  const CategoryMetricEntity({
    required this.label,
    required this.value,
    required this.count,
    required this.percentage,
  });
}

class TopEntityMetricEntity {
  final String guid;
  final String name;
  final double value;
  final double secondaryValue;

  const TopEntityMetricEntity({
    required this.guid,
    required this.name,
    required this.value,
    required this.secondaryValue,
  });
}

class StockHealthEntity {
  final int healthyCount;
  final int lowStockCount;
  final int outOfStockCount;
  final double totalInventoryValue;

  const StockHealthEntity({
    required this.healthyCount,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalInventoryValue,
  });
}

class DashboardAnalyticsEntity {
  final List<TimeSeriesPointEntity> salesTrend;
  final List<CategoryMetricEntity> paymentMethodBreakdown;
  final List<CategoryMetricEntity> invoiceTypeBreakdown;
  final List<TopEntityMetricEntity> topCustomersByBalance;
  final List<CategoryMetricEntity> materialsByGroup;
  final StockHealthEntity stockHealth;

  const DashboardAnalyticsEntity({
    required this.salesTrend,
    required this.paymentMethodBreakdown,
    required this.invoiceTypeBreakdown,
    required this.topCustomersByBalance,
    required this.materialsByGroup,
    required this.stockHealth,
  });
}
