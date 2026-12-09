class SubscriptionResponse {
  final String errorCode;
  final PaginationData? pagination;
  final List<SubscriptionData> subscription;

  SubscriptionResponse({
    required this.errorCode,
    this.pagination,
    required this.subscription,
  });

  factory SubscriptionResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionResponse(
      errorCode: json['error']?['code'] ?? '',
      pagination: json['pagination'] != null
          ? PaginationData.fromJson(json['pagination'])
          : null,
      subscription: (json['subscription'] as List<dynamic>?)
              ?.map((sub) => SubscriptionData.fromJson(sub))
              .toList() ??
          [],
    );
  }
}

class ApiErrorResponse {
  final String errorCode;
  final String errorMessage;

  const ApiErrorResponse({
    required this.errorCode,
    required this.errorMessage,
  });

  factory ApiErrorResponse.fromJson(Map<String, dynamic> json) {
    return ApiErrorResponse(
      errorCode: json['error']?['code']?.toString() ?? '',
      errorMessage: json['error']?['message']?.toString() ?? '',
    );
  }

  bool get isSuccess => errorCode == 'ERROR_CODE_SUCCESS';
}

class SubscriptionMemberResponse extends ApiErrorResponse {
  final List<SubscriptionMember> members;
  final int maxMember;

  const SubscriptionMemberResponse({
    required super.errorCode,
    required super.errorMessage,
    required this.members,
    required this.maxMember,
  });

  factory SubscriptionMemberResponse.fromJson(Map<String, dynamic> json) {
    final error = ApiErrorResponse.fromJson(json);
    return SubscriptionMemberResponse(
      errorCode: error.errorCode,
      errorMessage: error.errorMessage,
      members: (json['members'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(SubscriptionMember.fromJson)
              .toList() ??
          [],
      maxMember: int.tryParse(json['maxMember']?.toString() ?? '0') ?? 0,
    );
  }
}

class AddSubscriptionMemberResponse extends ApiErrorResponse {
  final SubscriptionMember? member;

  const AddSubscriptionMemberResponse({
    required super.errorCode,
    required super.errorMessage,
    this.member,
  });

  factory AddSubscriptionMemberResponse.fromJson(Map<String, dynamic> json) {
    final error = ApiErrorResponse.fromJson(json);
    final memberJson = json['member'];
    return AddSubscriptionMemberResponse(
      errorCode: error.errorCode,
      errorMessage: error.errorMessage,
      member: memberJson is Map<String, dynamic>
          ? SubscriptionMember.fromJson(memberJson)
          : null,
    );
  }
}

class SubscriptionMember {
  final String idUser;
  final String email;
  final String createdAt;
  final int deviceCount;

  const SubscriptionMember({
    required this.idUser,
    required this.email,
    required this.createdAt,
    required this.deviceCount,
  });

  factory SubscriptionMember.fromJson(Map<String, dynamic> json) {
    return SubscriptionMember(
      idUser: json['idUser']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      deviceCount: int.tryParse(json['deviceCount']?.toString() ?? '0') ?? 0,
    );
  }
}

class SubscriptionDeviceResponse {
  final String errorCode;
  final PaginationData? pagination;
  final List<SubscriptionDevice> devices;

  SubscriptionDeviceResponse({
    required this.errorCode,
    this.pagination,
    required this.devices,
  });

  factory SubscriptionDeviceResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionDeviceResponse(
      errorCode: json['error']?['code'] ?? '',
      pagination: json['pagination'] != null
          ? PaginationData.fromJson(json['pagination'])
          : null,
      devices: (json['devices'] as List<dynamic>?)
              ?.map((device) => SubscriptionDevice.fromJson(device))
              .toList() ??
          [],
    );
  }
}

class DeviceListResponse {
  final String errorCode;
  final List<Device> devices;
  final PaginationData pagination;

  DeviceListResponse({
    required this.errorCode,
    required this.devices,
    required this.pagination,
  });

  factory DeviceListResponse.fromJson(Map<String, dynamic> json) {
    return DeviceListResponse(
      errorCode: json['error']?['code'] ?? '',
      devices: (json['devices'] as List<dynamic>?)
              ?.map((device) => Device.fromJson(device))
              .toList() ??
          [],
      pagination: PaginationData.fromJson(json['pagination'] ?? {}),
    );
  }
}

class PaginationData {
  final String currentPage;
  final String pageSize;
  final String total;
  final String totalPages;

  PaginationData({
    required this.currentPage,
    required this.pageSize,
    required this.total,
    required this.totalPages,
  });

  factory PaginationData.fromJson(Map<String, dynamic> json) {
    return PaginationData(
      currentPage: json['currentPage'] ?? '1',
      pageSize: json['pageSize'] ?? '10',
      total: json['total'] ?? '0',
      totalPages: json['totalPages'] ?? '1',
    );
  }
}

class Device {
  final String idDevice;
  final String name;
  final String deviceFingerprint;
  final CountryData country;

  Device({
    required this.idDevice,
    required this.name,
    required this.deviceFingerprint,
    required this.country,
  });

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      idDevice: json['idDevice'] ?? '',
      name: json['name'] ?? '',
      deviceFingerprint: json['deviceFingerprint'] ?? '',
      country: CountryData.fromJson(json['country'] ?? {}),
    );
  }

  factory Device.empty() {
    return Device(
      idDevice: '',
      name: '',
      deviceFingerprint: '',
      country: CountryData.empty(),
    );
  }

  String get displayName => name.isEmpty ? 'Unknown Device' : name;
}

class CountryData {
  final String idCountry;
  final String name;
  final String flag;
  final String iso2;

  CountryData({
    required this.idCountry,
    required this.name,
    required this.flag,
    required this.iso2,
  });

  factory CountryData.fromJson(Map<String, dynamic> json) {
    return CountryData(
      idCountry: json['idCountry'] ?? '',
      name: json['name'] ?? '',
      flag: json['flag'] ?? '',
      iso2: json['iso2'] ?? '',
    );
  }

  factory CountryData.empty() {
    return CountryData(
      idCountry: '',
      name: '',
      flag: '',
      iso2: '',
    );
  }
}

class SubscriptionData {
  final String idSubscription;
  final String idPlan;
  final String name;
  final String expiredAt;
  final int totalDevice;
  final int maxDevice;
  final int currentDevice;
  final bool isOwner;
  final int maxMember;

  SubscriptionData({
    required this.idSubscription,
    required this.idPlan,
    required this.name,
    required this.expiredAt,
    required this.totalDevice,
    required this.maxDevice,
    required this.currentDevice,
    required this.isOwner,
    required this.maxMember,
  });

  factory SubscriptionData.fromJson(Map<String, dynamic> json) {
    return SubscriptionData(
      idSubscription: json['idSubscription'] ?? '',
      idPlan: json['idPlan'] ?? '',
      name: json['name']?.toString() ?? '',
      expiredAt: json['expiredAt']?.toString() ?? '',
      totalDevice: int.tryParse(json['totalDevice']?.toString() ?? '0') ?? 0,
      maxDevice: int.tryParse(json['maxDevice']?.toString() ?? '0') ?? 0,
      currentDevice:
          int.tryParse(json['currentDevice']?.toString() ?? '0') ?? 0,
      isOwner: json['isOwner'] == true,
      maxMember: int.tryParse(json['maxMember']?.toString() ?? '0') ?? 0,
    );
  }

  String get formattedExpiredDate {
    try {
      if (expiredAt.isEmpty) return 'No expiration';
      final timestamp = int.parse(expiredAt);
      final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
      return '${date.day} ${_getMonthName(date.month)} ${date.year}';
    } catch (e) {
      return 'Unknown';
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  String get deviceUsage => '$currentDevice/$maxDevice Used';

  bool get isFreeplan => idPlan == '019893530db67a1d80f3d490156ae505';

  bool get canManageMembers => isOwner && maxMember > 0;

  bool get isSharedPlan => !isOwner && !isFreeplan;

  bool get isActivePremium {
    if (isFreeplan) return false;
    final expirationTimestamp = int.tryParse(expiredAt);
    if (expirationTimestamp == null || expirationTimestamp <= 0) return true;
    final nowTimestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return expirationTimestamp > nowTimestamp;
  }

  String get planName {
    if (name.isNotEmpty) return name;
    return isFreeplan ? 'Free Plan' : 'Premium Plan';
  }
}

class SubscriptionDevice {
  final String idSubscriptionDevice;
  final String clientPublicWg;
  final bool isCurrentDevice;
  final String name;

  SubscriptionDevice({
    required this.idSubscriptionDevice,
    required this.clientPublicWg,
    required this.isCurrentDevice,
    required this.name,
  });

  factory SubscriptionDevice.fromJson(Map<String, dynamic> json) {
    return SubscriptionDevice(
      idSubscriptionDevice: json['idSubscriptionDevice'] ?? '',
      clientPublicWg: json['clientPublicWg'] ?? '',
      isCurrentDevice: json['isCurrentDevice'] ?? false,
      name: json['name'] ?? '',
    );
  }

  @override
  String toString() {
    return 'SubscriptionDevice{idSubscriptionDevice: $idSubscriptionDevice, clientPublicWg: $clientPublicWg, isCurrentDevice: $isCurrentDevice}';
  }

  String get deviceDisplayName => isCurrentDevice
      ? 'Current Device'
      : 'Device ${idSubscriptionDevice.substring(0, 8)}...';
}

class AuthTokenResponse {
  final String accessToken;
  final String refreshToken;
  final String errorCode;

  AuthTokenResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.errorCode,
  });

  factory AuthTokenResponse.fromJson(Map<String, dynamic> json) {
    return AuthTokenResponse(
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      errorCode: json['error']?['code'] ?? '',
    );
  }
}

class CountryResponse {
  final List<Country> countries;
  final String errorCode;

  CountryResponse({
    required this.countries,
    required this.errorCode,
  });

  factory CountryResponse.fromJson(Map<String, dynamic> json) {
    return CountryResponse(
      countries: (json['countries'] as List<dynamic>?)
              ?.map((e) => Country.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      errorCode: json['error']?['code'] ?? '',
    );
  }
}

class ServerResponse {
  final List<NodeVPN> servers;
  final String errorCode;

  ServerResponse({
    required this.servers,
    required this.errorCode,
  });

  factory ServerResponse.fromJson(Map<String, dynamic> json) {
    return ServerResponse(
      servers: (json['nodeVpns'] as List<dynamic>?)
              ?.map((e) => NodeVPN.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      errorCode: json['error']?['code'] ?? '',
    );
  }
}

class NodeVPN {
  final String idNodeVPN;
  final String ipPublic;
  final int? ping; // Latency in milliseconds
  final int? load; // Server load percentage

  NodeVPN({
    required this.idNodeVPN,
    required this.ipPublic,
    this.ping,
    this.load,
  });

  factory NodeVPN.fromJson(Map<String, dynamic> json) {
    return NodeVPN(
      idNodeVPN: json['idNodeVPN'] ?? '',
      ipPublic: json['ipPublic'] ?? '',
      ping: json['ping'],
      load: json['load'],
    );
  }

  // Create a copy with updated ping/load
  NodeVPN copyWith({
    String? idNodeVPN,
    String? ipPublic,
    int? ping,
    int? load,
  }) {
    return NodeVPN(
      idNodeVPN: idNodeVPN ?? this.idNodeVPN,
      ipPublic: ipPublic ?? this.ipPublic,
      ping: ping ?? this.ping,
      load: load ?? this.load,
    );
  }

  // Display name for server with location and index
  String displayNameWithLocation(String location, int index) {
    return '$location#${index + 1}';
  }

  // Fallback display name
  String get displayName {
    if (idNodeVPN.isEmpty) return 'Server Unknown';
    if (idNodeVPN.length < 8) return 'Server $idNodeVPN';
    return 'Server ${idNodeVPN.substring(0, 8)}';
  }
}

class Country {
  final String idCountry;
  final String name;
  final String flag;
  final String iso2;
  final int? totalServer;

  const Country({
    required this.idCountry,
    required this.name,
    required this.flag,
    required this.iso2,
    this.totalServer,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      idCountry: json['idCountry']?.toString() ?? '',
      name: json['name'] ?? '',
      flag: json['flag'] ?? '',
      iso2: json['iso2'] ?? '',
      totalServer: json['totalServer'] is int
          ? json['totalServer']
          : int.tryParse(json['totalServer']?.toString() ?? '0'),
    );
  }
}

class RoleResponse {
  final String roleName;
  final List<String> paths;
  final String email;
  final String idUser;
  final int remainingFree;
  final bool isFreeVpnOn;
  final dynamic error;

  RoleResponse({
    required this.roleName,
    required this.paths,
    required this.email,
    required this.idUser,
    required this.remainingFree,
    required this.isFreeVpnOn,
    required this.error,
  });

  factory RoleResponse.fromJson(Map<String, dynamic> json) {
    return RoleResponse(
      roleName: json['roleName'] ?? '',
      paths:
          (json['paths'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              [],
      email: json['email'] ?? '',
      idUser: json['idUser'] ?? '',
      remainingFree:
          int.tryParse(json['remainingFree']?.toString() ?? '0') ?? 0,
      isFreeVpnOn: json['isFreeVpnOn'] == true,
      error: json['error'],
    );
  }
}

class AppConfigResponse {
  final int freeSecondsPerDay;

  const AppConfigResponse({required this.freeSecondsPerDay});

  factory AppConfigResponse.fromJson(Map<String, dynamic> json) {
    final config = json['config'];
    final configJson = config is Map<String, dynamic>
        ? config
        : const <String, dynamic>{};
    return AppConfigResponse(
      freeSecondsPerDay:
          int.tryParse(configJson['freeSecondsPerDay']?.toString() ?? '0') ??
              0,
    );
  }
}

class FreeVpnState {
  final int remainingFree;
  final bool isFreeVpnOn;

  const FreeVpnState({
    required this.remainingFree,
    required this.isFreeVpnOn,
  });

  factory FreeVpnState.fromJson(Map<String, dynamic> json) {
    return FreeVpnState(
      remainingFree:
          int.tryParse(json['remainingFree']?.toString() ?? '0') ?? 0,
      isFreeVpnOn: json['isFreeVpnOn'] == true,
    );
  }
}

class PaginationRequest {
  final int pageNumber;
  final int pageSize;

  PaginationRequest({
    required this.pageNumber,
    required this.pageSize,
  });

  factory PaginationRequest.fromJson(Map<String, dynamic> json) {
    return PaginationRequest(
      pageNumber: json['pageNumber'] ?? 1,
      pageSize: json['pageSize'] ?? 100,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pageNumber': pageNumber,
      'pageSize': pageSize,
    };
  }
}

class CustomerSubscriptionServiceFetchDeviceRequest {
  final String idSubscription;
  final String idDevice;
  final String deviceFingerprint;
  final PaginationRequest pagination;

  CustomerSubscriptionServiceFetchDeviceRequest({
    required this.idSubscription,
    required this.idDevice,
    required this.deviceFingerprint,
    required this.pagination,
  });

  factory CustomerSubscriptionServiceFetchDeviceRequest.fromJson(
      Map<String, dynamic> json) {
    return CustomerSubscriptionServiceFetchDeviceRequest(
      idSubscription: json['id_subscription'] ?? '',
      idDevice: json['id_device'] ?? '',
      deviceFingerprint: json['device_fingerprint'] ?? '',
      pagination: json['pagination'] != null
          ? PaginationRequest.fromJson(json['pagination'])
          : PaginationRequest(pageNumber: 1, pageSize: 100),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_subscription': idSubscription,
      'id_device': idDevice,
      'device_fingerprint': deviceFingerprint,
      'pagination': pagination.toJson(),
    };
  }
}

class ApiResult<T> {
  final bool success;
  final String? message;
  final T? data;

  ApiResult({required this.success, this.message, this.data});
}

class WireGuardConfigResponse {
  final String errorCode;
  final String rawConfig;
  final String publicIp;
  final String countryName;
  // final String listDns;

  WireGuardConfigResponse({
    required this.errorCode,
    required this.rawConfig,
    required this.publicIp,
    required this.countryName,
  });

  factory WireGuardConfigResponse.fromJson(Map<String, dynamic> json) {
    return WireGuardConfigResponse(
      errorCode: json['error']?['code'] ?? '',
      rawConfig: json['rawConfig'] ?? '',
      publicIp: json['publicIp'] ?? '',
      countryName: json['countryName']?.toString().trim() ?? '',
    );
  }
}

class FetchAllowAppResponse {
  final String errorCode;
  final List<AllowApp> allowApps;

  FetchAllowAppResponse({
    required this.errorCode,
    required this.allowApps,
  });

  factory FetchAllowAppResponse.fromJson(Map<String, dynamic> json) {
    return FetchAllowAppResponse(
      errorCode: json['error']?['code'] ?? '',
      allowApps: (json['allowApps'] as List<dynamic>?)
              ?.map((e) => AllowApp.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class AllowApp {
  final String idAllowApp;
  final String appName;

  AllowApp({
    required this.idAllowApp,
    required this.appName,
  });

  factory AllowApp.fromJson(Map<String, dynamic> json) {
    return AllowApp(
      idAllowApp: json['idAllowApp'] ?? '',
      appName: json['appName'] ?? '',
    );
  }
}

class BackendResponse {
  final bool success;
  final String message;
  final dynamic data;

  BackendResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory BackendResponse.fromJson(Map<String, dynamic> json) {
    return BackendResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'],
    );
  }
}
