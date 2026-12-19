abstract final class ApiEndpoints {
  static const String health = '/health';
  static const String dashboardSummary = '/dashboard/summary';
  static const String dashboardAnalytics = '/dashboard/analytics';
  static const String radar = '/radar';

  static const String materials = '/materials';
  static String materialStock(String guid) => '/materials/$guid/stock';

  static const String customers = '/customers';
  static String customerStatement(String guid) => '/customers/$guid/statement';

  static const String recentInvoices = '/invoices/recent';
  static String invoiceItems(String guid) => '/invoices/$guid/items';

  static const String syncNow = '/sync';
  static const String syncSources = '/sync/sources';

  // Phase 2: Safe Staging & Smart Stocktake
  static const String stagingInboxSummary = '/staging/inbox/summary';
  static const String stagingStocktakes = '/staging/stocktakes';
  static String stagingStocktakeById(String id) => '/staging/stocktakes/$id';

  // Phase 3: Field Sales Orders, Cash Receipts & Rep Custody
  static const String stagingOrders = '/staging/orders';
  static String stagingOrderById(String id) => '/staging/orders/$id';
  static const String stagingReceipts = '/staging/receipts';
  static String stagingReceiptById(String id) => '/staging/receipts/$id';
  static const String stagingCustody = '/staging/custody';

  static const String exportDashboard = '/export/dashboard';
  static const String exportMaterials = '/export/materials';
  static const String exportCustomers = '/export/customers';
  static String exportCustomerStatement(String guid) =>
      '/export/customers/$guid/statement';
  static const String exportInvoices = '/export/invoices';
  static String exportInvoiceDetails(String guid) => '/export/invoices/$guid';
  static const String exportRadar = '/export/radar';
  static String exportStocktake(String id) => '/export/stocktakes/$id';
  static String exportSalesOrder(String id) => '/export/orders/$id';
  static String exportCashReceipt(String id) => '/export/receipts/$id';
  static const String exportCustody = '/export/custody';
}
