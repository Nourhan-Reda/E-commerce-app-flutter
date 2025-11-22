import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product_model.dart';

class FavoriteCubit extends Cubit<List<ProductModel>> {
  FavoriteCubit() : super([]) {
    _loadFavorites();
  }

  void _loadFavorites() async {
    final box = await Hive.openBox<ProductModel>('favorites');
    emit(box.values.toList());
  }

  void _saveFavorites() async {
    final box = await Hive.openBox<ProductModel>('favorites');
    await box.clear();
    for (var p in state) {
      await box.add(p);
    }
  }

  void addToFavorite(ProductModel product) {
    if (!state.any((p) => p.id == product.id)) {
      final current = List<ProductModel>.from(state)..add(product);
      emit(current);
      _saveFavorites();
    }
  }

  void removeFromFavorite(ProductModel product) {
    final current = List<ProductModel>.from(state)
      ..removeWhere((p) => p.id == product.id);
    emit(current);
    _saveFavorites();
  }

  void toggleFavorite(ProductModel product) {
    if (isFavorite(product.id)) {
      removeFromFavorite(product);
    } else {
      addToFavorite(product);
    }
  }

  bool isFavorite(String id) => state.any((p) => p.id == id);
}
