import '../entities/invoice_entities.dart';

abstract class InvoicesRepository {
  Future<List<InvoiceSummaryEntity>> getRecentInvoices({int limit = 30});
  Future<List<InvoiceSummaryEntity>?> getCachedRecentInvoices({int limit = 30});
  Future<List<InvoiceItemEntity>> getInvoiceItems(String guid);
}
