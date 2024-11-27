import 'package:flutter/material.dart';
import 'package:simettrica/services/customer_service.dart';
import 'package:simettrica/model/customer.dart';
import 'package:simettrica/widgets/utils.dart';

class CustomerImageProvider with ChangeNotifier {
  final CustomerService _customerService = CustomerService();

  List<CustomerImage> _allImages = [];
  List<CustomerImage> get allImages => _allImages;

  List<CustomerImage> _imagesInContext = [];
  List<CustomerImage> get imagesInContext => _imagesInContext;

  Map<String, List<CustomerImage>> get groupedImages =>
      CustomerImage.groupImagesByMonth(imagesInContext);

  LoadingState _state = LoadingState.initial;
  LoadingState get state => _state;

  Future<void> loadCustomerImages(String customerUid) async {
    _state = LoadingState.loading;
    notifyListeners();

    try {
      final images = await _customerService.getImages(customerUid);
      _allImages = _imagesInContext = images;

      _state = LoadingState.loaded;
    } catch (e) {
      _state = LoadingState.error;
    }

    notifyListeners();
  }

  void filterImages({String? year, String? month}) {
    _imagesInContext = allImages.where((image) {
      final date = image.datetime;
      final matchesYear = year == null || date.year.toString() == year;
      final matchesMonth = month == null || date.month.toString() == month;
      return matchesYear && matchesMonth;
    }).toList();

    notifyListeners();
  }
}
