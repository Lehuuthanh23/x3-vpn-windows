import 'dart:convert';
import 'package:x3vpn/data/api/api_service.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/data/models/api_models.dart';
import 'package:x3vpn/data/models/purchase_validation.dart';
import 'package:x3vpn/core/services/auth_service.dart';
import 'package:x3vpn/core/services/device_service.dart';

/// Custom exception for subscription device not exist error
class SubscriptionDeviceNotExistException implements Exception {
  final String message;

  const SubscriptionDeviceNotExistException(this.message);

  @override
  String toString() => 'SubscriptionDeviceNotExistException: $message';
}

const String baseUrl = "https://x3-be.biexce.com";
late AppLocalizations l10n;

///auth
const loginWithEmailUrl = "$baseUrl/auth.user.v1.UserService/LoginWithEmail";
const authTokenUrl = "$baseUrl/auth.user.v1.UserService/AuthEmailOTP";
const fetchMeUrl = "$baseUrl/auth.user.v1.UserService/Me";
const fetchAppConfigUrl =
    "$baseUrl/appconfig.v1.CustomerAppConfigService/FetchAppConfig";
const refreshAuthTokenUrl = "$baseUrl/auth.user.v1.UserService/RefreshToken";

const authAppleUrl = "$baseUrl/auth.user.v1.UserService/AuthAppleOAuth2";
const authGoogleUrl = "$baseUrl/auth.user.v1.UserService/AuthGoogleOAuth2";
const deleteAccountUrl = "$baseUrl/auth.user.v1.UserService/DeleteAccount";
const guestLoginUrl = "$baseUrl/auth.user.v1.UserService/GuestLogin";

///allowapp
const fetchAllowAppsUrl =
    "$baseUrl/allowapp.v1.CustomerAllowAppService/FetchAllowApp";

///vpn location
const fetchVpnLocationsUrl =
    "$baseUrl/vpn.location.v1.VpnLocationService/FetchVpnLocation";
const fetchPackagesUrl =
    "$baseUrl/vpn.package.v1.VpnPackageService/FetchVpnPackage";

//subscription

final String fetchAvailableCountryUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/FetchAvailableCountry";
final String fetchAvailableServerOfCountryUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/FetchAvailableServerOfCountry";
final String fetchSubscriptionUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/FetchSubscription";
final String fetchSubscriptionMemberUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/FetchSubscriptionMember";
final String addSubscriptionMemberUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/AddSubscriptionMember";
final String removeSubscriptionMemberUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/RemoveSubscriptionMember";

final String fetchSubscriptionDeviceUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/FetchSubscriptionDevice";
final String addDeviceUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/AddSubscriptionDevice";
final String removeDeviceUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/RemoveSubscriptionDevice";
final String fetchDeviceWgConfigUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/FetchDeviceWgConfig";
final String fetchAllowAppOfDeviceUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/FetchAllowAppOfDevice";
final String configAllowAppOfDeviceUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/ConfigAllowAppOfDevice";
final String changeServerUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/ChangeServer";
final String fetchDeviceList =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/FetchDevice";
final String createTicketUrl =
    "$baseUrl/billing.v1.CustomerBillingService/CreateTicket";
final String fetchSubscriptionPriceUrl =
    "$baseUrl/plan.v1.CustomerPlanService/FetchPlanPrice";
final String fetchPlanUrl = "$baseUrl/plan.v1.CustomerPlanService/FetchPlan";
final String startFreeVpnUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/StartFreeVpn";
final String stopFreeVpnUrl =
    "$baseUrl/subscription.v1.CustomerSubscriptionService/StopFreeVpn";

Future<AppConfigResponse> fetchAppConfig() async {
  final resp = await ApiService.instance.post(
    fetchAppConfigUrl,
    headers: {'Content-Type': 'application/json'},
    body: {},
  );

  if (resp.statusCode != 200 || resp.body.isEmpty) {
    throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
  }
  return AppConfigResponse.fromJson(jsonDecode(resp.body));
}

Future<FreeVpnState> startFreeVpn({required String token}) {
  return _updateFreeVpnState(url: startFreeVpnUrl, token: token);
}

Future<FreeVpnState> stopFreeVpn({
  required String token,
  Duration? timeout,
  bool freshConnection = false,
}) {
  return _updateFreeVpnState(
    url: stopFreeVpnUrl,
    token: token,
    timeout: timeout,
    freshConnection: freshConnection,
  );
}

class FreeVpnQuotaExceededException implements Exception {
  const FreeVpnQuotaExceededException();
}

Future<FreeVpnState> _updateFreeVpnState({
  required String url,
  required String token,
  Duration? timeout,
  bool freshConnection = false,
}) async {
  final resp = await ApiService.instance.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: {},
    timeout: timeout,
    freshConnection: freshConnection,
  );

  if (resp.statusCode != 200 || resp.body.isEmpty) {
    throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
  }

  final data = jsonDecode(resp.body) as Map<String, dynamic>;
  final errorCode = data['error']?['code'];
  if (errorCode == 'ERROR_CODE_SUBSCRIPTION_FREE_QUOTA_EXCEEDED') {
    throw const FreeVpnQuotaExceededException();
  }
  if (errorCode != null && errorCode != 'ERROR_CODE_SUCCESS') {
    throw Exception(data['error']?['message'] ?? 'Failed to update free VPN.');
  }
  final state = data['state'];
  if (state is! Map<String, dynamic>) {
    throw const FormatException('Missing free VPN state.');
  }
  return FreeVpnState.fromJson(state);
}

// Purchase validation endpoint
const String validatePurchaseUrl =
    "$baseUrl/billing.v1.CustomerBillingService/ReceiptIAP";

Future<Map<String, dynamic>> fetchSubscriptionPrice() async {
  final token = await AuthService().getAccessToken();
  print("token: $token");
  try {
    final resp = await ApiService.instance.post(
      fetchSubscriptionPriceUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {"idPlan": "019777b718ff750ab3fc2abac70ff6f7"},
    );

    final data = jsonDecode(resp.body);
    print("subscriptionData: $data");

    if (resp.statusCode != 200 || resp.body.isEmpty) {
      throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
    }

    return data;
  } catch (e) {
    throw Exception('Failed to fetch subscription price: $e');
  }
}

/// Một gói trong danh sách `FetchPlan`. Dùng cho màn Gói cước trên Windows
/// (không có IAP) để hiển thị tên/thời hạn/gía trước khi mở Web Checkout.
class WebPlan {
  const WebPlan({
    required this.idPlan,
    required this.name,
    this.price,
    this.currency,
    this.durationDays,
    this.maxMember = 0,
  });

  final String idPlan;
  final String name;
  final double? price;
  final String? currency;
  final int? durationDays;
  final int maxMember;
}

/// Lấy danh sách gói từ backend để hiển thị trên nền tảng không có IAP
/// (Windows). Parse "lenient" vì response Connect RPC có thể bỏ các trường
/// bằng 0/false và tên list không cố định.
Future<List<WebPlan>> fetchPlan({String? planType}) async {
  final token = await AuthService().getAccessToken();
  final resp = await ApiService.instance.post(
    fetchPlanUrl,
    headers: {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    },
    body: planType == null ? {} : {'planType': planType},
  );

  if (resp.statusCode != 200 || resp.body.isEmpty) {
    throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
  }
  final data = jsonDecode(resp.body);

  final List<dynamic> rawPlans;
  if (data is List) {
    rawPlans = data;
  } else if (data is Map<String, dynamic>) {
    final error = data['error'];
    if (error is Map<String, dynamic>) {
      final code = error['code']?.toString();
      if (code != null && code != 'ERROR_CODE_SUCCESS') {
        throw Exception(error['message']?.toString() ?? code);
      }
    }
    rawPlans = (data['plans'] ??
            data['plan'] ??
            data['items'] ??
            data['data'] ??
            const <dynamic>[]) as List<dynamic>;
  } else {
    rawPlans = const [];
  }

  final plans = <WebPlan>[];
  for (final item in rawPlans) {
    if (item is! Map<String, dynamic>) continue;
    final rawPrice = item['price'] ?? item['priceVnd'] ?? item['amount'];
    final price = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '');
    plans.add(
      WebPlan(
        idPlan: item['idPlan']?.toString() ?? item['id']?.toString() ?? '',
        name: item['name']?.toString() ?? item['planName']?.toString() ?? '',
        price: price == null ? null : price.toDouble(),
        currency: item['currency']?.toString() ?? item['currencyCode']?.toString(),
        durationDays: _parseIntLoose(item['durationDays'] ?? item['days']),
        maxMember: _parseIntLoose(item['maxMember']) ?? 0,
      ),
    );
  }
  return plans;
}

int? _parseIntLoose(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}

Future<Map<String, dynamic>> deleteAccount() async {
  final token = await AuthService().getAccessToken();
  print("token: $token");
  try {
    final resp = await ApiService.instance.post(
      deleteAccountUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {},
    );

    final data = jsonDecode(resp.body);
    print("deleteAccount: $data");

    if (resp.statusCode != 200 || resp.body.isEmpty) {
      throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
    }

    return data;
  } catch (e) {
    throw Exception('Failed to delete account: $e');
  }
}

Future<Map<String, dynamic>> guestLogin() async {
  final wgPublicKey = await DeviceService().getDeviceFingerprint();
  final phoneName = await DeviceService().getDeviceName();
  final resp = await ApiService.instance.post(guestLoginUrl,
      body: {'clientPublicWg': wgPublicKey, 'phoneName': phoneName});
  final data = jsonDecode(resp.body);
  return data;
}

Future<Map<String, dynamic>> socialAuth({
  required String signWith,
  required String identityToken,
  required String userIdentifier,
  required String authorizationCode,
  required String email,
}) async {
  try {
    final wgPublicKey = await DeviceService().getDeviceFingerprint();
    final phoneName = await DeviceService().getDeviceName();
    final url = signWith == "apple" ? authAppleUrl : authGoogleUrl;

    final resp = await ApiService.instance.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: {
        'identityToken': identityToken,
        'authorizationCode': authorizationCode,
        'email': email,
        'userIdentifier': userIdentifier,
        'clientPublicWg': wgPublicKey,
        'phoneName': phoneName,
      },
    );
    final data = jsonDecode(resp.body);
    print("BE Resp: $data");

    if (resp.statusCode == 200) {
      return data;
    } else {
      throw Exception(
          'Failed to auth $signWith: ${data['message'] ?? 'Unknown error'}');
    }
  } catch (e) {
    throw Exception('Failed to auth $signWith: $e');
  }
}

/// Đăng ký thiết bị mới
Future<Map<String, dynamic>> addDevice({
  required String token,
  required String idSubscription,
}) async {
  try {
    final response = await ApiService.instance.post(
      addDeviceUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {
        'idSubscription': idSubscription,
      },
    );

    final responseBody = jsonDecode(response.body);
    print("Add device idSubscription: $idSubscription");

    print("Add device response: $responseBody");

    if (response.statusCode == 200) {
      return responseBody;
    } else {
      throw Exception(
          'Failed to add device: ${responseBody['message'] ?? 'Unknown error'}');
    }
  } catch (e) {
    throw Exception('Failed to add device: $e');
  }
}

Future<CountryResponse> fetchAvailableCountry({
  required String token,
  String? idSubscription,
}) async {
  try {
    final resp = await ApiService.instance.post(
      fetchAvailableCountryUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {
        if (idSubscription != null && idSubscription.isNotEmpty)
          'idSubscription': idSubscription,
      },
    );

    if (resp.statusCode != 200 || resp.body.isEmpty) {
      throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    print("Country response: $data");
    final errorCode = data['error']?['code'];

    if (errorCode != "ERROR_CODE_SUCCESS") {
      throw Exception(
          'Failed to fetch available countries. Please try again later.');
    }

    return CountryResponse.fromJson(data);
  } catch (e) {
    throw Exception('Failed to fetch available countries: $e');
  }
}

Future<ServerResponse> fetchAvailableServerOfCountry({
  required String token,
  required int idCountry,
  String? idSubscription,
}) async {
  try {
    final resp = await ApiService.instance.post(
      fetchAvailableServerOfCountryUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {
        'idCountry': idCountry,
        if (idSubscription != null && idSubscription.isNotEmpty)
          'idSubscription': idSubscription,
      },
    );

    if (resp.statusCode != 200 || resp.body.isEmpty) {
      throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    final errorCode = data['error']?['code'];
    print("fetchAvailableServerOfCountry response: $data");
    if (errorCode != "ERROR_CODE_SUCCESS") {
      throw Exception(
          'Failed to fetch available servers of country. Please try again later.');
    }

    return ServerResponse.fromJson(data);
  } catch (e) {
    throw Exception('Failed to fetch available servers of country: $e');
  }
}

Future<SubscriptionResponse> fetchSubscription({required String token}) async {
  final resp = await ApiService.instance.post(
    fetchSubscriptionUrl,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: {},
    name: 'FetchSubscription',
    // This RPC only reads state, so replaying it after a transport failure is safe.
    maxRetries: 2,
    // A tunnel connect/disconnect changes the active network route. Do not
    // reuse a pooled socket that was opened through the previous route.
    freshConnection: true,
  );

  if (resp.statusCode != 200 || resp.body.isEmpty) {
    throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
  }

  final data = jsonDecode(resp.body);
  return SubscriptionResponse.fromJson(data);
}

Future<SubscriptionMemberResponse> fetchSubscriptionMember({
  required String token,
  required String idSubscription,
}) async {
  final resp = await ApiService.instance.post(
    fetchSubscriptionMemberUrl,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: {'idSubscription': idSubscription},
    name: 'FetchSubscriptionMember',
  );

  if (resp.statusCode != 200 || resp.body.isEmpty) {
    throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
  }
  return SubscriptionMemberResponse.fromJson(jsonDecode(resp.body));
}

Future<AddSubscriptionMemberResponse> addSubscriptionMember({
  required String token,
  required String idSubscription,
  required String email,
}) async {
  final resp = await ApiService.instance.post(
    addSubscriptionMemberUrl,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: {
      'idSubscription': idSubscription,
      'email': email,
    },
    name: 'AddSubscriptionMember',
  );

  if (resp.statusCode != 200 || resp.body.isEmpty) {
    throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
  }
  return AddSubscriptionMemberResponse.fromJson(jsonDecode(resp.body));
}

Future<ApiErrorResponse> removeSubscriptionMember({
  required String token,
  required String idSubscription,
  String? idUser,
}) async {
  final resp = await ApiService.instance.post(
    removeSubscriptionMemberUrl,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: {
      'idSubscription': idSubscription,
      if (idUser != null && idUser.isNotEmpty) 'idUser': idUser,
    },
    name: 'RemoveSubscriptionMember',
  );

  if (resp.statusCode != 200 || resp.body.isEmpty) {
    throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
  }
  return ApiErrorResponse.fromJson(jsonDecode(resp.body));
}

Future<SubscriptionDeviceResponse> fetchSubscriptionDevice(
    {required String token, required String idSubscription}) async {
  try {
    final resp = await ApiService.instance.post(
      fetchSubscriptionDeviceUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {"idSubscription": idSubscription},
    );

    final data = jsonDecode(resp.body);
    print("fetchSubscriptionDevice: $data");

    if (resp.statusCode != 200 || resp.body.isEmpty) {
      throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
    }

    return SubscriptionDeviceResponse.fromJson(data);
  } catch (e) {
    throw Exception('Failed to fetch subscription: $e');
  }
}

Future<DeviceListResponse> fetchDevices(
    {required String token, int pageSize = 100}) async {
  try {
    final resp = await ApiService.instance.post(
      fetchDeviceList,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {
        'pagination': {
          'pageSize': pageSize.toString(),
          'currentPage': '1',
        },
      },
    );

    final data = jsonDecode(resp.body);
    print(data);
    if (resp.statusCode != 200 || resp.body.isEmpty) {
      throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
    }

    return DeviceListResponse.fromJson(data);
  } catch (e) {
    throw Exception('Failed to fetch devices: $e');
  }
}

Future<Map<String, dynamic>> removeDevice(
    {required String token, required String idDevice}) async {
  try {
    final resp = await ApiService.instance.post(
      removeDeviceUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {
        'idSubscriptionDevice': idDevice,
      },
    );

    final data = jsonDecode(resp.body);
    print(data);
    if (resp.statusCode != 200 || resp.body.isEmpty) {
      throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
    }

    final errorCode = data['error']?['code'];
    if (errorCode != "ERROR_CODE_SUCCESS") {
      throw Exception('Failed to remove device ');
    }

    return data;
  } catch (e, stack) {
    print(stack);
    rethrow;
  }
}

Future<BackendResponse> supportTicket({
  required String token,
  required String code,
  required AppLocalizations l10n,
}) async {
  print("redeemCode: $code");
  final resp = await ApiService.instance.post(
    createTicketUrl,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: {
      'ticketId': code,
    },
  );
  final data = jsonDecode(resp.body);

  if (resp.statusCode != 200 || resp.body.isEmpty) {
    throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
  }

  final errorCode = data['error']?['code'];
  print(errorCode);

  if (errorCode == "ERROR_CODE_BILLING_REDEEM_CODE_HAS_BEEN_USED") {
    return BackendResponse(
      success: false,
      message: l10n.redeemCodeHasAlreadyBeenUsed,
      data: data,
    );
  }

  if (errorCode != "ERROR_CODE_SUCCESS") {
    return BackendResponse(
      success: false,
      message: l10n.failedRedeem,
      data: null,
    );
  }

  return BackendResponse(
    success: true,
    message: l10n.redeemSuccess,
    data: data,
  );
}

/// Refresh auth token using refresh token
Future<Map<String, dynamic>> refreshAuthToken() async {
  try {
    final authService = AuthService();
    final accessToken = await authService.getAccessToken();
    final refreshToken = await authService.getRefreshToken();

    if (accessToken == null || refreshToken == null) {
      throw Exception('No tokens found. Please login again.');
    }

    final resp = await ApiService.instance.post(
      refreshAuthTokenUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: {
        'refreshToken': refreshToken,
      },
    );

    if (resp.statusCode != 200 || resp.body.isEmpty) {
      throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    final errorCode = data['error']?['code'];
    if (errorCode != "ERROR_CODE_SUCCESS") {
      throw Exception(data['error']?['message'] ??
          'Failed to refresh auth token. Please try again later.');
    }

    // Tokens are at root level in response, not in data.data
    final newAccessToken = data['accessToken'];
    final newRefreshToken = data['refreshToken'];

    if (newAccessToken == null || newRefreshToken == null) {
      throw Exception('Invalid token response from server');
    }

    // Save new tokens
    await authService.saveTokens(
        accessToken: newAccessToken, refreshToken: newRefreshToken);

    print('Tokens refreshed successfully');
    return data;
  } catch (e) {
    print('Error refreshing token: $e');
    rethrow;
  }
}

Future<bool>? _guestLoginOperation;
Future<bool>? _startupAuthenticationOperation;

/// Handle guest login flow. Concurrent callers share the same operation so a
/// refresh failure, splash startup, and logout cannot create duplicate guest
/// accounts or repeat the setup APIs.
Future<bool> loginAsGuestAndSetup() {
  final pendingOperation = _guestLoginOperation;
  if (pendingOperation != null) return pendingOperation;

  final operation = _loginAsGuestAndSetup();
  _guestLoginOperation = operation;
  return operation.whenComplete(() {
    if (identical(_guestLoginOperation, operation)) {
      _guestLoginOperation = null;
    }
  });
}

Future<bool> _loginAsGuestAndSetup() async {
  final authService = AuthService();

  print('No tokens found, attempting guest login...');
  final guestSuccess = await authService.loginAsGuest();

  if (!guestSuccess) {
    print('Guest login failed, user needs to login');
    return false;
  }

  print('Guest login successful');

  try {
    final guestToken = await authService.getAccessToken();
    if (guestToken != null) {
      await _setupGuestDeviceAndSubscription(guestToken);
    }
  } catch (e) {
    print('⚠️ Guest device setup error (non-blocking): $e');
  }

  return true;
}

/// Clears identifiers owned by the rejected authenticated session, then
/// establishes one guest session. Callers must not retry the original
/// authenticated request with the resulting guest token.
Future<bool> fallbackToGuestSession() async {
  await AuthService().clearTokens();
  await DeviceService().clearCurrentDeviceId();
  await DeviceService().clearCurrentSubscriptionId();
  await DeviceService().clearCurrentIdPlan();
  return loginAsGuestAndSetup();
}

/// Handle token refresh once. A failed refresh falls back to a clean guest
/// session and stops; it must never recursively refresh the new guest token.
Future<bool> _handleTokenRefresh() async {
  final authService = AuthService();
  final shouldRefresh = await authService.shouldRefreshToken();

  if (!shouldRefresh) {
    print('Token refresh not needed');
    return true;
  }

  print('12+ hours since last app open, refreshing token...');
  try {
    await refreshAuthToken();
    print('Token refreshed successfully on startup');
    await authService.saveLastAppOpenTime();
    return true;
  } catch (error) {
    print('Error refreshing token on startup: $error');

    // Remove the rejected session before GuestLogin. Device/subscription IDs
    // belong to that session and must not leak into the guest setup.
    final guestSuccess = await fallbackToGuestSession();
    if (guestSuccess) {
      await authService.saveLastAppOpenTime();
    } else {
      print('Guest login failed after token refresh failure');
    }
    return guestSuccess;
  }
}

/// Automatically check and refresh token
Future<bool> checkAndRefreshTokenOnStartup() {
  final pendingOperation = _startupAuthenticationOperation;
  if (pendingOperation != null) return pendingOperation;

  final operation = _checkAndRefreshTokenOnStartup();
  _startupAuthenticationOperation = operation;
  return operation.whenComplete(() {
    if (identical(_startupAuthenticationOperation, operation)) {
      _startupAuthenticationOperation = null;
    }
  });
}

Future<bool> _checkAndRefreshTokenOnStartup() async {
  try {
    final authService = AuthService();
    final accessToken = await authService.getAccessToken();
    final refreshToken = await authService.getRefreshToken();

    // Early return: No tokens found, try guest login
    if (accessToken == null || refreshToken == null) {
      return await loginAsGuestAndSetup();
    }

    return await _handleTokenRefresh();
  } catch (e) {
    print('Error during startup token check: $e');
    return false;
  }
}

Future<AuthTokenResponse> fetchAuthToken({
  required String email,
  required String otp,
  required String deviceFingerprint,
  required String deviceName,
}) async {
  print("Trigger fetchAuthToken 2");
  final resp = await ApiService.instance.post(
    authTokenUrl,
    headers: {'Content-Type': 'application/json'},
    body: {
      'otp': otp, 'email': email,
      //  'deviceFingerprint': deviceFingerprint
      'clientPublicWg': deviceFingerprint,
      'phoneName': deviceName,
    },
  );
  final data = jsonDecode(resp.body);
  print(data);

  // print("deviceFingerprint: $deviceFingerprint");

  if (resp.statusCode == 200 &&
      data['error']?['code'] == "ERROR_CODE_SUCCESS") {
    return AuthTokenResponse.fromJson(data);
  } else {
    throw Exception(l10n.invalidOtp);
  }
}

Future<ApiResult<Map<String, dynamic>>> changeServer({
  required String token,
  required String idCountry,
  required String idSubscription,
}) async {
  try {
    final resp = await ApiService.instance.post(
      changeServerUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {
        'idSubscription': idSubscription,
        'idCountry': idCountry,
      },
    );
    print("idCountry: $idCountry | idSubscription: $idSubscription");

    if (resp.statusCode != 200 || resp.body.isEmpty) {
      return ApiResult(
          success: false,
          message: 'API error: ${resp.statusCode}, body: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    print("change server response: $data");
    final error = data['error'];
    if (error != null && error['code'] != "ERROR_CODE_SUCCESS") {
      print(error['code']);
      return ApiResult(
          success: false, message: error['code'] ?? 'Failed to change server.');
    }

    return ApiResult(success: true, data: data);
  } catch (e) {
    return ApiResult(success: false, message: 'System error: $e');
  }
}

/// Fetch WireGuard configuration for a device
Future<ApiResult<WireGuardConfigResponse>> fetchWgConfig({
  required String token,
  required String idDevice,
  required bool enableAllowApp,
}) async {
  try {
    final resp = await ApiService.instance.post(
      fetchDeviceWgConfigUrl,
      freshConnection: true,
      name: 'FetchWgConfig',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {
        'idSubscriptionDevice': idDevice,
        'enableAllowApp': enableAllowApp,
      },
    );
    if (resp.statusCode != 200 || resp.body.isEmpty) {
      return ApiResult(
          success: false,
          message: 'API error: ${resp.statusCode}, body: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    final errorCode = data['error']?['code'];

    if (errorCode != "ERROR_CODE_SUCCESS") {
      // Return error message with specific error code
      return ApiResult(success: false, message: errorCode ?? 'Unknown error');
    }

    // Nếu API trả về thành công nhưng không có cấu hình
    if (data['rawConfig'] == null || (data['rawConfig'] as String).isEmpty) {
      return ApiResult(
          success: false,
          message: 'Internal server error - no configuration available');
    }

    final wgConfig = WireGuardConfigResponse.fromJson(data);
    return ApiResult(success: true, data: wgConfig);
  } catch (e) {
    return ApiResult(success: false, message: 'System error: $e');
  }
}

Future<FetchAllowAppResponse> fetchAllowAppOfDevice({
  required String token,
  required String idDevice,
}) async {
  try {
    final resp = await ApiService.instance.post(
      fetchAllowAppOfDeviceUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {
        'idSubscriptionDevice': idDevice,
      },
    );

    if (resp.statusCode != 200 || resp.body.isEmpty) {
      throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    print(data);
    final errorCode = data['error']?['code'];

    if (errorCode != "ERROR_CODE_SUCCESS") {
      throw Exception(
          'Failed to fetch allow app of device: ${data['error']?['message'] ?? 'Unknown error'}');
    }

    return FetchAllowAppResponse.fromJson(data);
  } catch (e) {
    throw Exception('Failed to fetch allow app of device: $e');
  }
}

Future<Map<String, dynamic>> configAllowAppOfDevice({
  required String authToken,
  required String idDevice,
  required String idAllowApp,
  required bool isEnable,
}) async {
  try {
    final resp = await ApiService.instance.post(
      configAllowAppOfDeviceUrl,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
      body: {
        'idSubscriptionDevice': idDevice,
        'idAllowApp': idAllowApp,
        'isEnable': isEnable,
      },
    );

    if (resp.statusCode != 200 || resp.body.isEmpty) {
      throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    final errorCode = data['error']?['code'];
    if (errorCode != "ERROR_CODE_SUCCESS") {
      throw Exception(
          data['error']?['message'] ?? 'Failed to config allow app of device.');
    }
    return data;
  } catch (e) {
    throw Exception('Failed to config allow app of device: $e');
  }
}

Future<RoleResponse> fetchMe({
  required String token,
}) async {
  final resp = await ApiService.instance.post(
    fetchMeUrl,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: {},
  );

  if (resp.statusCode != 200 || resp.body.isEmpty) {
    throw Exception('API error: ${resp.statusCode}, body: ${resp.body}');
  }

  final data = jsonDecode(resp.body);

  final errorCode = data['error']?['code'];

  if (errorCode == "ERROR_CODE_INVALID_OTP_LOGIN") {
    throw Exception('Mã OTP không hợp lệ. Vui lòng thử lại.');
  }
  if (errorCode != "ERROR_CODE_SUCCESS") {
    throw Exception('Có lỗi xảy ra. Vui lòng thử lại sau.');
  }

  return RoleResponse.fromJson(data);
}

/// Validate purchase receipt with backend IAP service
Future<PurchaseValidationResponse> validatePurchaseWithBackend({
  required String receiptData,
}) async {
  final accessToken = await AuthService().getAccessToken();
  try {
    print("[IAP] Validating purchase with backend...");

    print('[IAP] Request data: ${jsonEncode({
          'receiptData': receiptData,
        })}');

    final response = await ApiService.instance.post(
      validatePurchaseUrl,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: {
        'receiptData': receiptData,
      },
    );

    print("[IAP] Backend response status: ${response.statusCode}");
    print("[IAP] Backend response body: ${response.body}");

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      final validationResponse =
          PurchaseValidationResponse.fromJson(responseData);

      print("[IAP] Validation result: ${validationResponse.isValid}");
      if (validationResponse.receiptInfo != null) {
        print("[IAP] Apple status: ${validationResponse.receiptInfo!.status}");
      }
      return validationResponse;
    } else {
      print("[IAP] HTTP Error response body: ${response.body}");
      return PurchaseValidationResponse(
        isValid: false,
        errorMessage: "Backend validation failed: HTTP ${response.statusCode}",
        serverTime: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
    }
  } catch (e) {
    print("[IAP] Error validating purchase: $e");
    return PurchaseValidationResponse(
      isValid: false,
      errorMessage: "Network error: $e",
      serverTime: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }
}

/// Setup device and subscription for guest user during startup
/// This is a simplified version that doesn't require BuildContext
Future<void> _setupGuestDeviceAndSubscription(String accessToken) async {
  try {
    print('🔄 Starting guest device and subscription setup...');

    // 1. Fetch user subscriptions
    final subscriptionResponse = await fetchSubscription(token: accessToken);
    if (subscriptionResponse.subscription.isEmpty) {
      print('⚠️ No subscriptions found for guest user, continuing anyway...');
      return;
    }

    await DeviceService().saveCurrentSubscriptionId(
        subscriptionResponse.subscription.first.idSubscription);
    await DeviceService()
        .saveCurrentIdPlan(subscriptionResponse.subscription.first.idPlan);

    // 2. Select the first active subscription (simplified logic for guest)
    final subscription = subscriptionResponse.subscription.first;
    print('✅ Selected subscription: ${subscription.idSubscription}');

    // 3. Try to fetch existing devices for this subscription
    try {
      final deviceResponse = await fetchSubscriptionDevice(
          token: accessToken, idSubscription: subscription.idSubscription);

      if (deviceResponse.devices.isNotEmpty) {
        // Device already exists, we're done
        final existingDevice = deviceResponse.devices.first;
        await DeviceService()
            .saveCurrentDeviceId(existingDevice.idSubscriptionDevice);
        print(
            '✅ Found existing device: ${existingDevice.idSubscriptionDevice}');
        print('✅ Guest device and subscription setup completed successfully');
        return;
      }
    } catch (e) {
      print('ℹ️ No existing devices found, will add new one: $e');
    }

    // 4. Add new device if no existing device found
    try {
      final addDeviceResponse = await addDevice(
        token: accessToken,
        idSubscription: subscription.idSubscription,
      );

      // Check if device was added successfully
      final errorCode = addDeviceResponse['error']?['code'];
      if (errorCode != 'ERROR_CODE_SUCCESS') {
        throw StateError(
          addDeviceResponse['error']?['message'] ??
              'Could not register the guest device.',
        );
      }

      // AddDevice does not consistently return the new ID. Read the device
      // list again and persist the server-side device associated with this
      // fingerprint so guest VPN connections can start immediately.
      final updatedDevices = await fetchSubscriptionDevice(
        token: accessToken,
        idSubscription: subscription.idSubscription,
      );
      if (updatedDevices.devices.isEmpty) {
        throw StateError('Guest device was added but could not be retrieved.');
      }

      SubscriptionDevice guestDevice;
      try {
        guestDevice = updatedDevices.devices.firstWhere(
          (device) => device.isCurrentDevice == true,
        );
      } catch (_) {
        guestDevice = updatedDevices.devices.first;
      }
      await DeviceService()
          .saveCurrentDeviceId(guestDevice.idSubscriptionDevice);
      print('✅ Guest device and subscription setup completed successfully');
    } catch (e) {
      print('⚠️ Failed to add device for guest user (continuing anyway): $e');
    }
  } catch (e) {
    print('⚠️ Guest device setup failed (non-blocking): $e');
  }
}
