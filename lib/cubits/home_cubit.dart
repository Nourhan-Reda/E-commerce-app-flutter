import 'package:flutter_bloc/flutter_bloc.dart';
import '../api/product_repository.dart';
import '../models/product_model.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<ProductModel> products;
  HomeLoaded(this.products);
}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}

class HomeCubit extends Cubit<HomeState> {
  final ProductRepository repository;
  HomeCubit(this.repository) : super(HomeInitial());

  void fetchProducts() async {
    emit(HomeLoading());
    try {
      // افترضنا ان fetchProducts بترجع List<ProductModel>
      final List<ProductModel> products = await repository.fetchProducts();
      emit(HomeLoaded(products));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
