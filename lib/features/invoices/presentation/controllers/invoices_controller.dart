import 'package:get/get.dart';
import '../../domain/entities/invoice_entities.dart';
import '../../domain/usecases/invoices_usecases.dart';

class InvoicesController extends GetxController {
  final GetRecentInvoicesUseCase _getRecentInvoices;
  final GetInvoiceItemsUseCase _getInvoiceItems;

  InvoicesController({
    required GetRecentInvoicesUseCase getRecentInvoices,
    required GetInvoiceItemsUseCase getInvoiceItems,
  })  : _getRecentInvoices = getRecentInvoices,
        _getInvoiceItems = getInvoiceItems;

  final RxList<InvoiceSummaryEntity> items = <InvoiceSummaryEntity>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  double get cashTotal => items
      .where((i) => !i.isCreditPayment)
      .fold(0.0, (s, i) => s + i.netTotal);

  double get creditTotal => items
      .where((i) => i.isCreditPayment)
      .fold(0.0, (s, i) => s + i.netTotal);

  @override
  void onInit() {
    super.onInit();
    fetchInvoices();
  }

  Future<void> fetchInvoices({bool clearMemory = false}) async {
    if (clearMemory) {
      items.clear();
    }

    if (items.isEmpty) {
      try {
        final cached = await _getRecentInvoices.cached();
        if (cached != null) {
          items.assignAll(cached);
        }
      } catch (_) {}
    }

    isLoading.value = true;
    errorMessage.value = '';
    try {
      items.assignAll(await _getRecentInvoices());
    } catch (e) {
      if (items.isEmpty) {
        errorMessage.value = e.toString();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<List<InvoiceItemEntity>> fetchInvoiceItems(String guid) =>
      _getInvoiceItems(guid);
}
