
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/order.dart';

class OrderProvider extends ChangeNotifier {

  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Order> orders = [];

  bool isLoading = false;

  Future<void> loadOrders() async {
    isLoading = true;
    notifyListeners();

    orders = await _db.getOrders();

    isLoading = false;
    notifyListeners();
  }

  Future<void> addOrder(Order order) async {
    await _db.saveOrder(order);

    await loadOrders();
  }
}
