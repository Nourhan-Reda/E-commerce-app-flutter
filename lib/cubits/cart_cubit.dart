import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product_model.dart';

class CartCubit extends Cubit<List<ProductModel>> {
  CartCubit() : super([]) {
    _loadCart();
  }

  void _loadCart() async {
    final box = await Hive.openBox<ProductModel>('cart');
    emit(box.values.toList());
  }

  void _saveCart() async {
    final box = await Hive.openBox<ProductModel>('cart');
    await box.clear();
    for (var p in state) {
      await box.add(p);
    }
  }

  void addToCart(ProductModel product) {
    if (!state.any((p) => p.id == product.id)) {
      final current = List<ProductModel>.from(state)..add(product);
      emit(current);
      _saveCart();
    }
  }

  void removeFromCart(ProductModel product) {
    final current = List<ProductModel>.from(state)
      ..removeWhere((item) => item.id == product.id);
    emit(current);
    _saveCart();
  }

  bool isInCart(String id) => state.any((p) => p.id == id);
}
