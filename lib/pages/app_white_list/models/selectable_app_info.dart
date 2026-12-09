enum TunnelingMode { all, specific }

enum SortOption { nameAsc, nameDesc, status }

class SelectableAppInfo {
  SelectableAppInfo({
    required this.appName,
    required this.idAllowApp,
    this.isWhitelisted = false,
  });

  final String appName;
  final String idAllowApp;
  bool isWhitelisted;
}
