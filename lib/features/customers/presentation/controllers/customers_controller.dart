import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/customer_entities.dart';
import '../../domain/usecases/customers_usecases.dart';

class CustomersController extends GetxController {
  final GetCustomersUseCase _getCustomers;
  final GetCustomerStatementUseCase _getStatement;

  CustomersController({
    required GetCustomersUseCase getCustomers,
    required GetCustomerStatementUseCase getStatement,
  })  : _getCustomers = getCustomers,
        _getStatement = getStatement;

  final TextEditingController searchTextCtrl = TextEditingController();
  final RxList<CustomerEntity> items = <CustomerEntity>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  double get totalDebits => items
      .where((c) => c.currentBalance > 0)
      .fold(0.0, (s, c) => s + c.currentBalance);

  double get totalCredits => items
      .where((c) => c.currentBalance < 0)
      .fold(0.0, (s, c) => s + c.currentBalance.abs());

  @override
  void onInit() {
    super.onInit();
    debounce<String>(
      searchQuery,
      (_) => fetchCustomers(),
      time: const Duration(milliseconds: 350),
    );
    fetchCustomers();
  }

  @override
  void onClose() {
    searchTextCtrl.dispose();
    super.onClose();
  }

  void clearSearch() {
    searchTextCtrl.clear();
    searchQuery.value = '';
    fetchCustomers();
  }

  Future<void> fetchCustomers({bool clearMemory = false}) async {
    if (clearMemory) {
      items.clear();
    }

    if (items.isEmpty) {
      try {
        final cached = await _getCustomers.cached(search: searchQuery.value);
        if (cached != null) {
          items.assignAll(cached);
        }
      } catch (_) {}
    }

    isLoading.value = true;
    errorMessage.value = '';
    try {
      items.assignAll(await _getCustomers(search: searchQuery.value));
    } catch (e) {
      if (items.isEmpty) {
        errorMessage.value = e.toString();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<List<CustomerStatementLineEntity>> fetchStatement(String guid) =>
      _getStatement(guid);
}
