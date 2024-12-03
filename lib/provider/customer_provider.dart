import 'package:flutter/material.dart';
import 'package:simettrica/model/customer.dart';
import 'package:simettrica/services/customer_service.dart';
import 'package:simettrica/tools/misc.dart';

class CustomerProvider with ChangeNotifier {
  final CustomerService _customerService = CustomerService();
  List<Customer>? _customers;
  List<Customer>? _filteredCustomers;
  LoadingState _state = LoadingState.initial;

  List<Customer>? get customers => _customers;
  List<Customer>? get filteredCustomers => _filteredCustomers;
  LoadingState get state => _state;

  Future<void> loadCustomers() async {
    _state = LoadingState.loading;

    try {
      _customers = await _customerService.get();
      _filteredCustomers = _customers;
      _state = LoadingState.loaded;
    } catch (e) {
      _state = LoadingState.error;
    }

    notifyListeners();
  }

  Future<String?> createOrUpdate(Customer customer) async {
    _state = LoadingState.loading;

    String? response;
    try {
      response = await _customerService.createOrUpdate(customer);
      _state = LoadingState.loaded;
    } catch (e) {
      _state = LoadingState.error;
    }

    notifyListeners();
    return response;
  }

  Future<void> delete(String uid) async {
    _state = LoadingState.loading;

    try {
      await _customerService.delete(uid);
      _state = LoadingState.loaded;
    } catch (e) {
      _state = LoadingState.error;
    }

    notifyListeners();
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
    _state = LoadingState.loading;

    List<CustomerImage>? images;
    try {
      images = await _customerService.getImages(customerUid);
      _state = LoadingState.loaded;
    } catch (e) {
      _state = LoadingState.error;
    }

    notifyListeners();
    return images;
  }

  Future<void> saveImage(String customerUid, CustomerImage customerImg) async {
    _state = LoadingState.loading;

    try {
      await _customerService.saveImage(customerUid, customerImg);
      _state = LoadingState.loaded;
    } catch (e) {
      _state = LoadingState.error;
    }

    notifyListeners();
  }

  void reset() {
    _customers = null;
    _filteredCustomers = null;
    notifyListeners();
  }
}
