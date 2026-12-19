import '../entities/customer_entities.dart';
import '../repositories/customers_repository.dart';

class GetCustomersUseCase {
  final CustomersRepository _repo;
  GetCustomersUseCase(this._repo);

  Future<List<CustomerEntity>> call({String search = '', int limit = 100}) =>
      _repo.getCustomers(search: search, limit: limit);

  Future<List<CustomerEntity>?> cached({String search = '', int limit = 100}) =>
      _repo.getCachedCustomers(search: search, limit: limit);
}

class GetCustomerStatementUseCase {
  final CustomersRepository _repo;
  GetCustomerStatementUseCase(this._repo);

  Future<List<CustomerStatementLineEntity>> call(
    String guid, {
    int limit = 50,
  }) =>
      _repo.getCustomerStatement(guid, limit: limit);
}
