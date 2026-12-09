import 'dart:async';

import 'package:flutter/foundation.dart';

import '../repositories/order_repository.dart' show OrderRepository;
import '../features/orders/order.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _repository;
  Timer? _timer;

  Order? _order;
  bool _isLoading = false;
  String? _error;

  Order? get order => _order;
  bool get isLoading => _isLoading;
  String? get error => _error;

  OrderProvider(this._repository);

  Future<void> loadOrder({required String token, required int id}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _order = await _repository.getOrderById(token: token, id: id);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void startPolling({required String token, required int id}) {
    stopPolling();
    loadOrder(token: token, id: id);
    _timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      await loadOrder(token: token, id: id);
    });
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> refresh({required String token, required int id}) async {
    await loadOrder(token: token, id: id);
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}
