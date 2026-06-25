import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/bill.dart';
import '../../../models/product.dart';

class CartNotifier extends Notifier<List<BillItem>> {
  @override
  List<BillItem> build() => [];

  void addItem(Product product) {
    final existing = state.indexWhere((i) => i.barcode == product.barcode);
    if (existing != -1) {
      // already in cart — increment quantity
      final updated = List<BillItem>.from(state);
      updated[existing].quantity += 1;
      state = updated;
    } else {
      state = [
        ...state,
        BillItem(
          barcode: product.barcode,
          name: product.name,
          price: product.price,
          quantity: 1,
        ),
      ];
    }
  }

  void incrementItem(String barcode) {
    final updated = List<BillItem>.from(state);
    final index = updated.indexWhere((i) => i.barcode == barcode);
    if (index != -1) {
      updated[index].quantity += 1;
      state = updated;
    }
  }

  void decrementItem(String barcode) {
    final updated = List<BillItem>.from(state);
    final index = updated.indexWhere((i) => i.barcode == barcode);
    if (index != -1) {
      if (updated[index].quantity <= 1) {
        updated.removeAt(index);
      } else {
        updated[index].quantity -= 1;
      }
      state = updated;
    }
  }

  void removeItem(String barcode) {
    state = state.where((i) => i.barcode != barcode).toList();
  }

  void clearCart() {
    state = [];
  }

  double get total =>
      state.fold(0, (sum, item) => sum + item.subtotal);
}

final cartProvider = NotifierProvider<CartNotifier, List<BillItem>>(
  CartNotifier.new,
);

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (sum, item) => sum + item.subtotal);
});