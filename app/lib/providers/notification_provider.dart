import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../features/notifications/models/order_notification.dart';
import '../repositories/notification_repository.dart';
import '../repositories/api_client.dart';
import '../features/orders/api_order_repository.dart';
import 'auth_provider.dart';

class NotificationProvider extends ChangeNotifier {
  static const _timeout = Duration(seconds: 5);

  NotificationProvider(this._auth, this._repo) {
    _lastToken = _auth.token;
    _auth.addListener(_onAuthChanged);

    // Jangan panggil notifyListeners() secara sinkron di constructor.
    Future.microtask(() {
      _isInitializing = false;
      notifyListeners();
    });
  }

  final AuthProvider _auth;
  final ApiNotificationRepository _repo;

  final List<AppNotification> _items = <AppNotification>[];
  bool _isLoading = false;
  String? _error;
  String? _lastToken;
  bool _isInitializing = true;

  List<AppNotification> get items => List.unmodifiable(_items);

  int get unreadCount => _items.where((item) => !item.isRead).length;

  bool get isLoading => _isLoading;

  String? get error => _error;

  bool get isInitializing => _isInitializing;

  final List<OrderNotification> _orderNotifications = <OrderNotification>[];
  String? _orderError;

  List<OrderNotification> get orderNotifications => List.unmodifiable(_orderNotifications);

  String? get orderError => _orderError;

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    final token = _auth.token;
    if (token == _lastToken) return;
    _lastToken = token;
    if (token == null) {
      _items.clear();
      _error = null;
      _isLoading = false;
      notifyListeners();
      return;
    }
    load();
  }

  Future<void> load() async {
    final token = _auth.token;
    if (token == null) {
      _items.clear();
      _error = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final fetched = await _repo.getNotifications(token).timeout(_timeout);
      _items
        ..clear()
        ..addAll(fetched);
      _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await _auth.clearToken();
      }
      _error = _message(e);
    } catch (e) {
      _error = _message(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load();

  Future<void> add(AppNotification notification) async {
    if (_auth.token == null) return;
    _items.insert(0, notification);
    _error = null;
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final token = _auth.token;
    if (token == null) return;
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].isRead) return;
    final previous = _items[index];
    _items[index] = previous.copyWith(isRead: true);
    _error = null;
    notifyListeners();
    try {
      final updated = await _repo.markAsRead(token, id).timeout(_timeout);
      _items[index] = updated;
      notifyListeners();
    } catch (e) {
      _items[index] = previous;
      _error = _message(e);
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    final token = _auth.token;
    if (token == null || unreadCount == 0) return;
    final previous = List<AppNotification>.from(_items);
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
    _error = null;
    notifyListeners();
    try {
      await _repo.markAllAsRead(token).timeout(_timeout);
    } catch (e) {
      _items
        ..clear()
        ..addAll(previous);
      _error = _message(e);
      notifyListeners();
    }
  }

  Future<void> remove(String id) async {
    final token = _auth.token;
    if (token == null) return;
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final removed = _items.removeAt(index);
    _error = null;
    notifyListeners();
    try {
      await _repo.delete(token, id).timeout(_timeout);
    } catch (e) {
      _items.insert(index, removed);
      _error = _message(e);
      notifyListeners();
    }
  }

  Future<void> clearAll() async {
    final token = _auth.token;
    if (token == null && _items.isEmpty && _orderNotifications.isEmpty) return;
    final previous = List<AppNotification>.from(_items);
    final previousOrders = List<OrderNotification>.from(_orderNotifications);
    _items.clear();
    _orderNotifications.clear();
    _error = null;
    _orderError = null;
    notifyListeners();
    try {
      if (token != null) {
        await _repo.deleteAll(token).timeout(_timeout);
        await loadOrderNotifications(token);
      }
    } catch (e) {
      _items
        ..clear()
        ..addAll(previous);
      _orderNotifications
        ..clear()
        ..addAll(previousOrders);
      _error = _message(e);
      notifyListeners();
    }
  }

  static String _message(Object error) =>
      error.toString().replaceFirst('Exception: ', '');

  Future<void> loadOrderNotifications(String token) async {
    final orderRepo = ApiOrderRepository(_auth);
    try {
      final fetched = await orderRepo.getOrderNotifications(token).timeout(_timeout);
      _orderNotifications
        ..clear()
        ..addAll(fetched);
      _orderError = null;
      notifyListeners();
    } catch (e) {
      _orderError = _message(e);
      notifyListeners();
    }
  }
}
