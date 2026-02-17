// How to use Public AP
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/product.dart';

class ApiService {
  static const String url = "https://fakestoreapi.com/products";
  static Future<List<Product>> fetchProduct() async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List jsonData = json.decode(response.body);
      return jsonData.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load products.");
    }
  }
}
