import '../../entities/coffee.dart';

/// Cart item model representing an item in the shopping cart
class CartItem {
  final String id;
  final Coffee coffee;
  final String? dessert;
  final String size;
  final double price;
  final int quantity;

  CartItem({
    required this.id,
    required this.coffee,
    this.dessert,
    this.size = 'M',
    this.price = 0,
    this.quantity = 1,
  });

  double get totalPrice => price * quantity;
}

/// Shopping cart manager using singleton pattern
class CartManager {
  static final CartManager _instance = CartManager._internal();
  factory CartManager() => _instance;
  CartManager._internal();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.length;

  double get totalAmount {
    return _items.fold(0, (sum, item) => sum + item.totalPrice);
  }

  void addItem(CartItem item) {
    _items.add(item);
  }

  void removeItem(String itemId) {
    _items.removeWhere((item) => item.id == itemId);
  }

  void updateQuantity(String itemId, int quantity) {
    final index = _items.indexWhere((item) => item.id == itemId);
    if (index != -1 && quantity > 0) {
      _items[index] = CartItem(
        id: _items[index].id,
        coffee: _items[index].coffee,
        dessert: _items[index].dessert,
        size: _items[index].size,
        price: _items[index].price,
        quantity: quantity,
      );
    } else if (quantity <= 0) {
      removeItem(itemId);
    }
  }

  void clearCart() {
    _items.clear();
  }

  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;
}
