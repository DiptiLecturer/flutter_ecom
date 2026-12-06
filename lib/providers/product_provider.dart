
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../database/database_helper.dart';

class ProductProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Product> _products = [];

  bool isLoading = false;

  String errorMessage = '';

  String searchQuery = '';

  String sortType = 'Default';

  List<Product> get products {
    List<Product> result = _products.where((product) {
      return product.title.toLowerCase().contains(
        searchQuery.toLowerCase(),
      );
    }).toList();

    if (sortType == 'Price Low to High') {
      result.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortType == 'Price High to Low') {
      result.sort((a, b) => b.price.compareTo(a.price));
    } else if (sortType == 'Rating') {
      result.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (sortType == 'Alphabetical') {
      result.sort((a, b) => a.title.compareTo(b.title));
    }

    return result;
  }

  Future<void> loadProducts() async {
    isLoading = true;
    errorMessage = '';

    notifyListeners();

    // First load local products
    try {
      _products = await _db.getProducts();
    } catch (e) {
      errorMessage = 'Could not read local products';
    }

    notifyListeners();

    // Then try to refresh from API
    try {
      final apiProducts = await _api.fetchProducts();

      await _db.insertProducts(apiProducts);

      _products = await _db.getProducts();
    } catch (e) {
      if (_products.isEmpty) {
        errorMessage = 'No internet and no saved products';
      }
    }

    isLoading = false;

    notifyListeners();
  }

  void searchProducts(String value) {
    searchQuery = value;
    notifyListeners();
  }

  void changeSort(String value) {
    sortType = value;
    notifyListeners();
  }
}
