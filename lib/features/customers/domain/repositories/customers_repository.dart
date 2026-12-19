import '../entities/customer_entities.dart';

abstract class CustomersRepository {
  Future<List<CustomerEntity>> getCustomers({
    String search = '',
    int limit = 100,
  });

  Future<List<CustomerEntity>?> getCachedCustomers({
    String search = '',
    int limit = 100,
  });

  Future<List<CustomerStatementLineEntity>> getCustomerStatement(
    String guid, {
    int limit = 50,
  });
}
