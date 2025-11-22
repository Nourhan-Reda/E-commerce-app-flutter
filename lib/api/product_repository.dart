import 'package:dio/dio.dart';
import '../models/product_model.dart';

class ProductRepository {
  final Dio _dio = Dio();

  Future<List<ProductModel>> fetchProducts() async {
    final response = await _dio.get(
      'https://690e4923bd0fefc30a040b18.mockapi.io/products',
    );

    final data = response.data as List;

    return data.map((p) => ProductModel(
      name: p['name'],
      price: p['price'].toString(),
      image: p['image'],
      category: p['category'],
      description: p['description'],
      stock: p['stock'],
      id: p['id'],
    )).toList();
  }
}
