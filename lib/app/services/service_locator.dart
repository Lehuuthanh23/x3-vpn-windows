import 'package:x3vpn/core/services/auth_service.dart';
import 'package:x3vpn/data/api/service_locator_api_client.dart';
import 'package:x3vpn/data/api/api_service.dart';
import '../../core/enum/user_state.dart';
import 'connectivity_service.dart';
import 'shared_preferences_service.dart';

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();

  static ApiClient get apiClient => _instance._apiClient;
  static ApiService get api => _instance._apiService;

  static ConnectivityService get connectivity => _instance._connectivityService;
  static SharedPreferencesService get sharedPrefs =>
      _instance._sharedPreferencesService;

  late final ConnectivityService _connectivityService;

  late final ApiClient _apiClient;
  late final ApiService _apiService;
  late final SharedPreferencesService _sharedPreferencesService;

  factory ServiceLocator() => _instance;

  ServiceLocator._internal();

  /// Guest sessions replace an expired token and let the failed call run once
  /// more. A signed-in account keeps its own refresh flow.
  Future<String?> _recoverGuestToken() async {
    final userState = await AuthService().getUserState();
    if (!userState.isGuest) return null;
    final loggedIn = await AuthService().loginAsGuest();
    if (!loggedIn) return null;
    return AuthService().getAccessToken();
  }

  Future<void> initialize() async {
    _sharedPreferencesService = SharedPreferencesService();
    _connectivityService = ConnectivityService();
    _apiService = ApiService();
    _apiService.recoverGuestToken = _recoverGuestToken;
    ApiService.bind(_apiService);
    _apiClient = ApiClient();
  }
}
