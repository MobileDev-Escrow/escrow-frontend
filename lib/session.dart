import 'package:flutter/foundation.dart';

import 'api.dart';
import 'models.dart';

/// App-wide session: who is logged in, plus small caches the list
/// screens share so a state change (pay, ship, release) refreshes everywhere.
class Session extends ChangeNotifier {
  static final Session instance = Session._();
  Session._();

  final api = Api.instance;

  AppUser? user;
  List<Deal> deals = [];
  List<AppNotification> notifications = [];
  bool loadedDeals = false;

  bool get loggedIn => user != null;

  void setUser(AppUser value) {
    user = value;
    notifyListeners();
  }

  Future<void> applyToken(String token) async {
    await api.saveToken(token);
    await me();
  }

  Future<void> me() async {
    try {
      final data = await api.get('/api/auth/me/');
      user = AppUser.fromJson(data);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadDeals({String? role, String? status, String? q}) async {
    final params = <String, String>{
      if (role != null) 'role': role,
      if (status != null) 'status': status,
      if (q != null && q.isNotEmpty) 'q': q,
    };
    final suffix = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
    final data = await api.getList('/api/deals/$suffix');
    deals = data.map((e) => Deal.fromJson(e)).toList();
    loadedDeals = true;
    notifyListeners();
  }

  /// Single-deal refresh keeps lists and detail screens in sync.
  Future<Deal> refreshDeal(int id) async {
    final data = await api.get('/api/deals/$id/');
    final deal = Deal.fromJson(data);
    final i = deals.indexWhere((d) => d.id == id);
    if (i >= 0) {
      deals[i] = deal;
    } else {
      deals.insert(0, deal);
    }
    notifyListeners();
    return deal;
  }

  void upsertDeal(Deal deal) {
    final i = deals.indexWhere((d) => d.id == deal.id);
    if (i >= 0) {
      deals[i] = deal;
    } else {
      deals.insert(0, deal);
    }
    notifyListeners();
  }

  Future<void> loadNotifications() async {
    final data = await api.getList('/api/notifications/');
    notifications = data.map((e) => AppNotification.fromJson(e)).toList();
    notifyListeners();
  }

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  Future<void> logout() async {
    try {
      await api.post('/api/auth/logout/');
    } catch (_) {}
    await api.clearToken();
    user = null;
    deals = [];
    notifications = [];
    loadedDeals = false;
    notifyListeners();
  }
}
