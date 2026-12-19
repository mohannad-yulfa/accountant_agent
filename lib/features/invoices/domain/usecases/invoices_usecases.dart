import '../entities/invoice_entities.dart';
import '../repositories/invoices_repository.dart';

class GetRecentInvoicesUseCase {
  final InvoicesRepository _repo;
  GetRecentInvoicesUseCase(this._repo);

  Future<List<InvoiceSummaryEntity>> call({int limit = 30}) =>
      _repo.getRecentInvoices(limit: limit);

  Future<List<InvoiceSummaryEntity>?> cached({int limit = 30}) =>
      _repo.getCachedRecentInvoices(limit: limit);
}

class GetInvoiceItemsUseCase {
  final InvoicesRepository _repo;
  GetInvoiceItemsUseCase(this._repo);

  Future<List<InvoiceItemEntity>> call(String guid) =>
      _repo.getInvoiceItems(guid);
}
