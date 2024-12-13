import 'package:simettrica/core/providers/base_provider.dart';
import 'package:simettrica/data/model/customer_image.dart';
import 'package:simettrica/data/services/customer_service.dart';
import 'package:simettrica/core/enums/loading_state.dart';

class CustomerImageProvider extends BaseProvider {
  final CustomerService _customerService = CustomerService();

  List<CustomerImage> _allImages = [];
  List<CustomerImage> get allImages => _allImages;

  List<CustomerImage> _imagesInContext = [];
  List<CustomerImage> get imagesInContext => _imagesInContext;

  Map<String, List<CustomerImage>> get groupedImages =>
      CustomerImage.groupImagesByMonth(imagesInContext);

  Future<void> loadCustomerImages(String customerUid) async {
    setLoadingState(LoadingState.loading);

    try {
      final images = await _customerService.getImages(customerUid);
      _allImages = _imagesInContext = images;

      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }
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
