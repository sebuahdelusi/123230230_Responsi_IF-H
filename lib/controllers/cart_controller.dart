import 'package:get/get.dart';
import '../models/product.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import 'product_controller.dart';

class CartController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final NotificationService _notificationService = Get.find<NotificationService>();

  final RxList<String> cartItemIds = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  void loadCart() {
    cartItemIds.assignAll(_storageService.getCartItems());
  }

  bool isProductInCart(int productId) {
    return cartItemIds.contains(productId.toString());
  }

  Future<void> toggleCart(Product product) async {
    final productIdStr = product.id.toString();
    if (isProductInCart(product.id)) {
      await _storageService.removeFromCart(productIdStr);
      cartItemIds.remove(productIdStr);

      await _notificationService.showNotification(
        id: product.id,
        title: 'dhapus dari cart',
        body: '${product.title} dihapus dari cart.',
      );
    } else {
      await _storageService.addToCart(productIdStr);
      cartItemIds.add(productIdStr);

      await _notificationService.showNotification(
        id: product.id,
        title: 'ditmabhasdjas ke cart 🛒',
        body: '${product.title} ditambah ke cart. Price: \$${product.price}',
      );
    }
  }

  List<Product> get cartProducts {
    final ProductController productController = Get.find<ProductController>();
    return cartItemIds
        .map((id) => productController.getProductById(int.parse(id)))
        .whereType<Product>()
        .toList();
  }

  double get totalCartPrice {
    return cartProducts.fold(0.0, (sum, product) => sum + product.price);
  }

  Future<void> checkout() async {
    if (cartItemIds.isEmpty) return;

    final itemCount = cartItemIds.length;
    final totalPrice = totalCartPrice.toStringAsFixed(2);

    for (var id in List.from(cartItemIds)) {
      await _storageService.removeFromCart(id);
    }
    cartItemIds.clear();

    await _notificationService.showNotification(
      id: 201,
      title: '🛍️ order dipasangggggg!',
      body: 'tengs sudah beli bre! beli $itemCount totalnyah \$$totalPrice.',
    );

    Get.snackbar(
      'Success',
      'Checkout berhasil! order dipasangg.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
