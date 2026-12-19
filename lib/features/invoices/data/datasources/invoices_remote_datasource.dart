import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/invoice_models.dart';

abstract class InvoicesRemoteDataSource {
  Future<List<InvoiceSummaryModel>> getRecentInvoices({int limit = 30});
  Future<List<InvoiceItemModel>> getInvoiceItems(String guid);
}

class InvoicesRemoteDataSourceImpl implements InvoicesRemoteDataSource {
  final DioClient _client;

  InvoicesRemoteDataSourceImpl(this._client);

  @override
  Future<List<InvoiceSummaryModel>> getRecentInvoices({int limit = 30}) async {
    final data = await _client.get(
      ApiEndpoints.recentInvoices,
      queryParameters: {'limit': limit},
    );
    return (data as List)
        .map((e) =>
            InvoiceSummaryModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<List<InvoiceItemModel>> getInvoiceItems(String guid) async {
    final data = await _client.get(ApiEndpoints.invoiceItems(guid));
    return (data as List)
        .map((e) =>
            InvoiceItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
