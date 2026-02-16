import 'package:flutter/foundation.dart';
import 'package:legaacy_beats_318/models/beat.dart';
import 'package:legaacy_beats_318/models/cart_item.dart';
import 'package:legaacy_beats_318/models/lease_option.dart';

class CartModel extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  double get totalPrice => _items.fold(0, (total, current) => total + current.leaseOption.price);

  void add(Beat beat, LeaseOption option) {
    _items.add(CartItem(beat: beat, leaseOption: option));
    notifyListeners();
  }

  void remove(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
