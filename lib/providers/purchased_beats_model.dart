import 'package:flutter/foundation.dart';
import 'package:legaacy_beats_318/models/cart_item.dart';
import 'package:legaacy_beats_318/models/purchased_item.dart';

class PurchasedBeatsModel extends ChangeNotifier {
  final List<PurchasedItem> _items = [];

  List<PurchasedItem> get items => _items;

  void add(CartItem cartItem) {
    if (!_items.any((p) => p.beat.title == cartItem.beat.title && p.leaseOption.title == cartItem.leaseOption.title)) {
      _items.add(PurchasedItem(beat: cartItem.beat, leaseOption: cartItem.leaseOption));
      notifyListeners();
    }
  }

  void addAll(List<CartItem> cartItems) {
    for (var item in cartItems) {
      add(item);
    }
    notifyListeners();
  }
}
