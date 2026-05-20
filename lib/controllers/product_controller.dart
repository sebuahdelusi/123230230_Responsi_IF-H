import 'package:get/get.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  final RxList<Product> products = <Product>[].obs;
  final RxList<String> categories = <String>[].obs;

  final RxBool isLoadingProducts = false.obs;
  final RxBool isLoadingCategories = false.obs;

  final RxString selectedCategory = 'all'.obs;
  final RxString searchQuery = ''.obs;

  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    await Future.wait([
      fetchCategories(),
      fetchProducts(),
    ]);
  }

  Future<void> fetchProducts() async {
    isLoadingProducts.value = true;
    errorMessage.value = '';
    try {
      final fetched = await _apiService.fetchProducts();
      products.assignAll(fetched);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoadingProducts.value = false;
    }
  }

  Future<void> fetchCategories() async {
    isLoadingCategories.value = true;
    try {
      final fetched = await _apiService.fetchCategories();
      categories.assignAll(['all', ...fetched]);
    } catch (e) {
      categories.assignAll(['all', 'beauty', 'fragrances', 'furniture', 'groceries']);
    } finally {
      isLoadingCategories.value = false;
    }
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  List<Product> get filteredProducts {
    return products.where((product) {
      final matchesCategory = selectedCategory.value == 'all' ||
          product.category.toLowerCase() == selectedCategory.value.toLowerCase();
      final matchesSearch = product.title.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          product.description.toLowerCase().contains(searchQuery.value.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  Product? getProductById(int id) {
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
