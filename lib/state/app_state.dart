import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_client.dart';
import '../api/api_service.dart';
import '../l10n/strings.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  AppState() {
    client = ApiClient();
    api = ApiService(client);
  }

  late final ApiClient client;
  late final ApiService api;

  bool ready = false;
  bool busy = false;
  String lang = 'en';
  String? token;
  String? userId;
  String phone = '';
  UserProfile? user;
  List<CategoryItem> categories = [];
  List<OfferItem> offers = [];
  List<OfferItem> tasks = [];
  List<TxnItem> history = [];
  List<InviteOffer> inviteOffers = [];
  String? lastError;

  L10n get l10n => L10n(lang);
  String t(String key) => l10n.t(key);
  bool get loggedIn => token != null && token!.isNotEmpty;
  bool get kycVerified => user?.verified == true;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    lang = prefs.getString('lang') ?? 'en';
    token = prefs.getString('token');
    userId = prefs.getString('user_id');
    phone = prefs.getString('phone') ?? '';
    client.token = token;
    if (loggedIn) {
      try {
        await refreshProfile();
      } on ApiException catch (e) {
        if (e.unauthorized) await signOut(remote: false);
      } catch (_) {}
    }
    ready = true;
    notifyListeners();
  }

  Future<void> setLang(String value) async {
    lang = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', value);
    notifyListeners();
  }

  Future<void> saveSession({required String token, required String userId, required String phone}) async {
    this.token = token;
    this.userId = userId;
    this.phone = phone;
    client.token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('user_id', userId);
    await prefs.setString('phone', phone);
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    user = await api.getDetails();
    notifyListeners();
  }

  Future<void> loadHome() async {
    lastError = null;
    try {
      await refreshProfile();
      if (kycVerified) {
        final results = await Future.wait([
          api.getCategories(),
          api.getOffers(),
          api.myTasks(),
        ]);
        categories = results[0] as List<CategoryItem>;
        offers = results[1] as List<OfferItem>;
        tasks = results[2] as List<OfferItem>;
      }
    } on ApiException catch (e) {
      lastError = e.message;
      if (e.unauthorized) await signOut(remote: false);
    } catch (e) {
      lastError = e.toString();
    }
    notifyListeners();
  }

  Future<void> loadHistory() async {
    history = await api.transactions();
    notifyListeners();
  }

  Future<void> loadInvite() async {
    inviteOffers = await api.inviteOffer();
    notifyListeners();
  }

  Future<void> signOut({bool remote = true}) async {
    if (remote && loggedIn) {
      try {
        await api.logout();
      } catch (_) {}
    }
    token = null;
    user = null;
    client.token = null;
    categories = [];
    offers = [];
    tasks = [];
    history = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }
}
