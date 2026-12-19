import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/customer_models.dart';

abstract class CustomersRemoteDataSource {
  Future<List<CustomerModel>> getCustomers({String search = '', int limit = 100});
  Future<List<CustomerStatementLineModel>> getCustomerStatement(String guid,
      {int limit = 50});
}

class CustomersRemoteDataSourceImpl implements CustomersRemoteDataSource {
  final DioClient _client;

  CustomersRemoteDataSourceImpl(this._client);

  @override
  Future<List<CustomerModel>> getCustomers(
      {String search = '', int limit = 100}) async {
    final data = await _client.get(
      ApiEndpoints.customers,
      queryParameters: {'search': search, 'limit': limit},
    );
    return (data as List)
        .map((e) => CustomerModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<List<CustomerStatementLineModel>> getCustomerStatement(String guid,
      {int limit = 50}) async {
    final data = await _client.get(
      ApiEndpoints.customerStatement(guid),
      queryParameters: {'limit': limit},
    );
    return (data as List)
        .map((e) => CustomerStatementLineModel.fromJson(
            Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
