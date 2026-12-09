enum UserState {
  guest,

  authenticated,
}

extension UserStateExtension on UserState {
  bool get hasFullAccess => this == UserState.authenticated;

  bool get isGuest => this == UserState.guest;

  bool get isAuthenticated => this == UserState.authenticated;

  String get description {
    switch (this) {
      case UserState.guest:
        return 'Guest access';
      case UserState.authenticated:
        return 'Full access';
    }
  }
}
