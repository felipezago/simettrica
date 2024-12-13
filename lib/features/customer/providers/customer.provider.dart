import 'package:simettrica/core/providers/base_provider.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/model/customer_image.dart';
import 'package:simettrica/data/services/customer_service.dart';
import 'package:simettrica/core/enums/loading_state.dart';

class CustomerProvider extends BaseProvider {
  final CustomerService _customerService = CustomerService();
  List<Customer>? _customers;
  List<Customer>? _filteredCustomers;

  List<Customer>? get customers => _customers;
  List<Customer>? get filteredCustomers => _filteredCustomers;

  Future<void> loadCustomers() async {
    setLoadingState(LoadingState.loading);

    try {
      _customers = await _customerService.get();
      _filteredCustomers = _customers;
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }
  }

  Future<String?> createOrUpdate(Customer customer) async {
    setLoadingState(LoadingState.loading);

    String? response;
    try {
      response = await _customerService.createOrUpdate(customer);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }

    return response;
  }

  Future<void> delete(String uid) async {
    setLoadingState(LoadingState.error);

    try {
      await _customerService.delete(uid);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }
  }

  void searchCustomers(String query) {
    if (query.isEmpty) {
      _filteredCustomers = _customers;
    } else {
      _filteredCustomers = _customers
          ?.where((customer) =>
              customer.name.toLowerCase().contains(query.toLowerCase()) ||
              (customer.phone != null && customer.phone!.contains(query)))
          .toList();
    }
    notifyListeners();
  }

  Future<List<CustomerImage>?> getImages(String customerUid) async {
    setLoadingState(LoadingState.loading);

    List<CustomerImage>? images;
    try {
      images = await _customerService.getImages(customerUid);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }

    return images;
  }

  Future<void> saveImage(String customerUid, CustomerImage customerImg) async {
    setLoadingState(LoadingState.loading);

    try {
      await _customerService.saveImage(customerUid, customerImg);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }
  }

  void reset() {
    _customers = null;
    _filteredCustomers = null;
    notifyListeners();
  }
}
