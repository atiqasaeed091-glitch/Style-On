
import 'package:get/get.dart';
import 'package:myapp/models/cart_item.dart';

class CartController extends GetxController {
  var cartItems = <CartItem>[].obs;

  double get totalPrice => cartItems.fold(0, (sum, item) => sum + item.price);

  void toggleItem(CartItem item) {
    if (cartItems.any((cartItem) => cartItem.title == item.title)) {
      cartItems.removeWhere((cartItem) => cartItem.title == item.title);
    } else {
      cartItems.add(item);
    }
  }

  bool isItemInCart(CartItem item) {
    return cartItems.any((cartItem) => cartItem.title == item.title);
  }
}
