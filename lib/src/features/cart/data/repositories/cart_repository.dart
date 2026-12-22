import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';

class CartRepository {
  CartRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _cartKey = 'cart_items';

  List<CartItem> loadCart() {
    final jsonString = _prefs.getString(_cartKey);
    if (jsonString == null || jsonString.isEmpty) return [];
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCart(List<CartItem> items) async {
    final jsonList = items.map((e) => e.toJson()).toList();
    await _prefs.setString(_cartKey, jsonEncode(jsonList));
  }

  Future<void> clearCart() async {
    await _prefs.remove(_cartKey);
  }
}
