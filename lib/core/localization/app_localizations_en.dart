import 'app_localizations.dart';

class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn();

  @override
  String get welcomeToX3VPN => 'Welcome to X3 VPN';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get signInWithEmail => 'Sign in with your email to continue';

  @override
  String get enterOtpCode => 'Enter the 6-digit code sent to your email';

  @override
  String get email => 'Email';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get continueText => 'Continue';

  @override
  String get verifyCode => 'Verify Code';

  @override
  String get resendCode => 'Resend Code';

  @override
  String get privacyAndSecurity => 'We respect your privacy and security';

  @override
  String get termsAndPolicy =>
      "By continuing, you agree to X3 VPN's Consumer Terms and Usage Policy";

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get otpCode => 'OTP Code';

  @override
  String get pleaseEnterOtp => 'Please enter the 6-digit code';

  @override
  String get codeResentTo => 'A new code has been sent to';

  @override
  String get otpSentTo => 'An OTP has been sent to';

  @override
  String get invalidOtp => 'Invalid OTP code, please try again.';

  @override
  String get signInToContinue => 'Sign in to your account to continue.';

  @override
  String get enterOtpToContinue =>
      'We sent a code to your email. Enter it below to verify.';

  @override
  String get wrongEmail => 'Not your email?';

  @override
  String get didNotReceiveCode => "Didn't receive the code?";

  @override
  String get resend => 'Resend';

  @override
  String get information => 'Information';

  @override
  String get ourCommitment => 'Our Commitment';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get logout => 'Logout';

  @override
  String get navIpCheck => 'Quick Check';

  @override
  String get navHistory => 'History';

  @override
  String get navVpn => 'VPN';

  @override
  String get appAllow => 'Allow App';

  @override
  String get navPackages => 'Packages';

  @override
  String get navProfile => 'Profile';

  @override
  String get validUntil => 'Valid Until';

  @override
  String get unProtected => 'You are not protected';

  @override
  String get protected => 'You are protected';

  @override
  String get unProtectedDescriptions => 'Your data can be read by others';

  @override
  String get protectedDescriptions =>
      'No one - not even us - can read your data';

  @override
  String get protectTip =>
      'If you don\'t turn on VPN when using public WiFi - your data can be exposed';

  @override
  String get navTitleSettings => 'Settings';

  @override
  String get splitTunnelingTitle => 'Split Tunneling';

  @override
  String get splitTunnelingDesc => 'Allow specific apps to use the VPN.';

  @override
  String get confirmLogout => 'Are you sure you want to log out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get splitTunnelingSearch => 'Search for apps';

  @override
  String get confirm => 'CONFIRM';

  @override
  String get byContinuingYouAgreeTo => 'By continuing, you agree to the';

  @override
  String get termsAndConditions => 'Terms and Conditions';

  @override
  String get orContinueWith => 'Or continue with';

  String get chooseSignInMethod => 'Choose your sign-in method';

  String get orSignInWithEmail => 'Or sign in with email';

  @override
  String get userName => 'Jessica Miller';

  @override
  String get yourPlan => 'Your Plan';

  @override
  String get settings => 'Settings';

  @override
  String get and => 'and';

  // App White List / Split Tunneling
  @override
  String get allowAllApps => 'All Apps are protected';

  @override
  String get allowAllAppsDescription =>
      'You can allow specific apps to use the VPN.';

  @override
  String get allowAllAppsButton => 'Show more Apps';

  @override
  String get tunnelingMode => 'Tunneling Mode';

  @override
  String get allowAll => 'Allow All';

  @override
  String get custom => 'Custom';

  @override
  String get tryAdjustingYourSearchTerms => 'Try adjusting your search terms';

  @override
  String get noServersFound => 'No servers found';

  @override
  String get selectedServer => 'Selected';

  @override
  String get universalProtectionMode => 'Universal Protection Mode';

  @override
  String get universalProtectionDescription =>
      'Currently, all applications are routed through the secure VPN connection. To manage individual apps, switch to "Custom" mode.';

  @override
  String get allAppsProtectedStatus => 'All your applications are protected';

  @override
  String get loadingApplications => 'Loading applications...';

  @override
  String get searchApplications => 'Search applications';

  @override
  String get noApplicationsFound => 'No applications found';

  @override
  String get tryAdjustingSearch => 'Try adjusting your search criteria';

  @override
  String get applicationsCount => 'applications';

  @override
  String get nameAsc => 'Name (A-Z)';

  @override
  String get nameDesc => 'Name (Z-A)';

  @override
  String get status => 'Status';

  @override
  String get selectAll => 'Select All';

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get splitTunnelingHelp => 'Split Tunneling';

  @override
  String get splitTunnelingHelpDescription =>
      'Split tunneling allows you to choose which apps should bypass the VPN connection. These apps will use your regular internet connection instead.';

  @override
  String get gotIt => 'Got it';

  @override
  String get settingsSaved => 'Your settings have been saved.';

  @override
  String get maxDeviceReached =>
      'You have reached the maximum number of devices allowed.';

  @override
  String get invalidAccount => 'Invalid account';

  @override
  String get deviceRegistrationFailed => 'Device registration failed';

  @override
  String get pleaseDisconnectToVPNFirst => 'Please Disconnect to VPN first';

  @override
  String get disconnectVpn => 'Disconnect';

  @override
  String get vpnConnectFailed => 'Failed to connect VPN. Please try again.';

  @override
  String get freeVpnQuotaExceededTitle => "Today's free time is used up";

  @override
  String get freeVpnQuotaExceededMessage =>
      "You've used all of your free VPN time for today. Please come back tomorrow, or upgrade to keep connecting.";

  @override
  String get vpnDisconnectFailed =>
      'Failed to disconnect VPN. Please try again.';

  @override
  String get vpnServersLoadFailed =>
      'Failed to load servers. Please try again.';

  @override
  String get vpnMissingData => 'Required account data is missing.';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get pleaseSubscribeFirst => 'Please subscribe first';

  @override
  String get speedTest => 'Speed Test';

  @override
  String get speedTestInformation => 'Test information';
  @override
  String get speedTestServer => 'Server';
  @override
  String get nearestAvailableServer => 'Nearest available server';
  @override
  String get speedTestProtocol => 'Protocol';
  @override
  String get savedTests => 'Saved tests';
  @override
  String get testFailed => 'Test failed';
  @override
  String get testingDownload => 'Testing download';
  @override
  String get testingUpload => 'Testing upload';
  @override
  String get testingPing => 'Testing ping';
  @override
  String get testCompleted => 'Test completed';
  @override
  String get readyToTest => 'Ready to test';
  @override
  String get speedTestProgress => 'Speed test progress';
  @override
  String get percentLabel => 'percent';
  @override
  String get downloadLabel => 'Download';
  @override
  String get uploadLabel => 'Upload';
  @override
  String get pingLabel => 'Ping';
  @override
  String get recentTests => 'Recent tests';
  @override
  String get startTest => 'Start test';
  @override
  String get stopTest => 'Stop test';
  @override
  String get retryTest => 'Retry test';
  @override
  String get speedTestNetworkDescription => 'X3 VPN speed test • HTTPS';
  @override
  String get guestAccount => 'Guest Account';
  @override
  String get account => 'Account';
  @override
  String get noEmailAvailable => 'No email available';
  @override
  String get subscriptionActivated => 'Subscription Activated!';
  @override
  String get premiumFeaturesReady => 'Your premium features are now ready';
  @override
  String get signInWithAppleButton => 'Sign in with Apple';
  @override
  String get signInWithGoogleButton => 'Sign in with Google';
  @override
  String get vipActive => 'VIP ACTIVE';
  @override
  String get vipStandby => 'VIP STANDBY';
  @override
  String get premiumLabel => 'PREMIUM';
  @override
  String get uptimeLabel => 'UPTIME';
  @override
  String get saveChanges => 'Save Changes';

  @override
  String get redeemPremiumDescription => 'Enter code to activate Premium';

  @override
  String get planInfo => 'Plan Infomation';

  @override
  String get failedRedeem => 'Failed to redeem code';
  @override
  String get redeemSuccess => 'Redeem code successfully';
  @override
  String get redeemCodeHasAlreadyBeenUsed =>
      'Redeem code has already been used';
  @override
  String get redeemCodeInvalid => 'Redeem code invalid';
  @override
  String get devices => 'Devices';

  @override
  String get initializingSec => 'Initializing security...';

  @override
  String get sendingRequest => 'Sending request to server...';

  @override
  String get checkingYourIP => 'Checking your IP...';

  @override
  String get checkingYourInternet => 'Checking your internet...';

  @override
  String get completed => 'Completed';

  // IP Check Screen
  @override
  String get ipCheckTitle => 'IP Check';

  @override
  String get analyzingConnection => 'Analyzing connection...';

  @override
  String get analyzingConnectionDesc =>
      'We are analyzing your connection for security issues';

  @override
  String get yourIpAddress => 'Your IP address';

  @override
  String get copyIp => 'Copy IP';

  @override
  String get ipCopied => 'IP address copied!';

  @override
  String get connectionError => 'Connection error';

  @override
  String get refreshConnection => 'Refresh connection';

  @override
  String get tapToConnect => "TAP TO CONNECT";

  @override
  String get stepCheckingIp => 'Checking IP address';

  @override
  String get stepCheckingLocation => 'Checking location';

  @override
  String get stepCheckingSpeed => 'Checking speed';

  @override
  String get stepCheckingSecurity => 'Checking security';

  @override
  String get stepComplete => 'Complete';

  @override
  String get howWeProtectYou => 'How we protect you?';

  @override
  String get howWeProtectYouDesc =>
      'We create an encrypted tunnel and protect your data';

  @override
  String get safeOnPublicWifi => 'Safe on public Wi-Fi';

  @override
  String get safeOnPublicWifiDesc =>
      'When using Wi-Fi at cafes or airports, hackers cannot read your data';

  @override
  String get errorFetchingIp => 'Error fetching IP address';

  @override
  String get tryAgain => 'Try again';

  @override
  String get connectionTimeout => 'Connection timeout';

  @override
  String get networkError => 'Network error';

  @override
  String get youAreProtected => 'You are protected';

  @override
  String get connectionNotSecure => 'Connection not secure';

  @override
  String get errorOccurred => 'An error occurred';

  @override
  String get cannotConnectService => 'Cannot connect to service.';

  @override
  String get checkAgain => 'Check again';

  @override
  String get connectionAnalysis => 'Connection analysis';

  @override
  String get liveAnalysis => 'Live Analysis';

  @override
  String get securityStatus => 'Security Status';

  @override
  String get analysisProgress => 'Analysis Progress';

  @override
  String get connectionFailed => 'Connection Failed';

  @override
  String get connectingToServer => 'Connecting to server...';

  @override
  String get retry => 'Retry';

  // Purchase Screen
  @override
  String get chooseYourProtectionPlan => 'Choose your protection plan';

  @override
  String get noCommitmentRequired => 'No commitment required.';

  @override
  String get cancelAnytime => 'You can cancel anytime.';

  @override
  String get subscriptionWillAutoRenew =>
      'Subscription will auto-renew until cancelled.';

  @override
  String get subscriptionInfo => 'Subscription and privacy info';

  @override
  String get startSubscription => 'START SUBSCRIPTION';

  @override
  String get restore => 'Restore';

  @override
  String get mostPopular => 'Most Popular';

  @override
  String get yearlyPlan => '1 Year Plan';

  @override
  String get sixMonthPlan => '6 Month Plan';

  @override
  String get monthlyPlan => '1 Month Plan';

  @override
  String get days => 'days';

  @override
  String get perMonth => '/month';

  @override
  String get loadingPackageInfo => 'Loading package info...';

  // Purchase flow messages
  @override
  String get purchaseConfirmation => 'Purchase Confirmation';

  @override
  String get purchaseConfirmationMessage =>
      'Are you sure you want to purchase this package?';

  @override
  String get confirmPurchase => 'Confirm';

  @override
  String get cancelPurchase => 'Cancel';

  @override
  String get processingPayment => 'Processing payment...';

  @override
  String get pleaseWaitWhileWeProcess =>
      'Please wait while we process your payment';

  @override
  String get purchaseSuccess => 'Purchase Successful!';

  @override
  String get purchaseSuccessMessage =>
      'Thank you for trusting and using our service.';

  @override
  String get purchaseError => 'Purchase Error';

  @override
  String get userCancelledPayment => 'User cancelled payment';

  @override
  String get purchaseNetworkError => 'Network error';

  @override
  String get storeError => 'App store error';

  @override
  String get unknownPurchaseError => 'Unknown purchase error';

  // Restore functionality
  @override
  String get restoring => 'Restoring purchases...';

  @override
  String get restoreSuccess => 'Restore Successful!';

  @override
  String get restoreSuccessMessage =>
      'Found and restored your Premium package.';

  @override
  String get restoreNoTransactions => 'No Transactions Found';

  @override
  String get restoreNoTransactionsMessage =>
      'This Apple ID has no Premium packages purchased.';

  @override
  String get restoreError => 'Restore error';

  @override
  String get restoreNetworkError => 'Network error. Please try again.';

  @override
  String get restoreStoreError => 'App Store error. Please try again later.';

  @override
  String get restoreServiceUnavailable => 'Restore service unavailable';

  // Security and trust
  @override
  String get securePaymentByApple => 'Secure payment by Apple';

  @override
  String get alreadySubscribed => 'You already have Premium!';

  @override
  String get alreadySubscribedMessage =>
      'Enjoy all premium features of the app.';

  @override
  String get enjoyPremiumFeatures => 'Enjoy all premium features';

  // Legal links
  @override
  String get privacyPolicyLink => 'Privacy Policy';

  @override
  String get termsOfServiceLink => 'Terms of Service';

  @override
  String get cannotOpenLink => 'Cannot open link';

  // Package details
  @override
  String get packageName => 'Package';

  @override
  String get duration => 'Duration';

  @override
  String get price => 'Price';

  @override
  String get discount => 'Discount';

  @override
  String get confirmPurchaseQuestion =>
      'Are you sure you want to purchase this package?';

  // Home Screen Messages
  @override
  String get pleaseLoginFirstToChangeServer =>
      'Please login first to change server';

  @override
  String get changeServerSuccessfully => 'Change server successfully';

  @override
  String get errorPrefix => 'Error';

  @override
  String get statusActive => 'ACTIVE';

  @override
  String get statusStandby => 'STANDBY';

  @override
  String get changeServerButton => 'CHANGE';

  @override
  String get changeVpnServerLabel => 'Change VPN server';

  // Creative Success Messages
  @override
  String get loadingDialogMessage => 'Loading...';

  @override
  String get serverChangeSuccessMessage =>
      'Your connection has been successfully routed through the new server. Enjoy blazing-fast speeds! ⚡';

  @override
  String get serverChangeErrorTitle => '⚠️ Server Switch Failed';

  @override
  String get serverChangeErrorMessage =>
      'Oops! We couldn\'t switch servers right now. Please try again in a moment.';

  @override
  String get loginRequiredTitle => '🔐 Authentication Required';

  @override
  String get loginRequiredMessage =>
      'Please sign in to your account first to unlock server switching capabilities.';

  // Ticket Support Messages
  @override
  String get ticketIdLabel => 'Ticket ID';

  @override
  String get ticketSentSuccessfully => '🎉 Support ticket sent successfully!';

  @override
  String get ticketResponseMessage =>
      'You will receive a response via email as soon as possible.';

  @override
  String get ticketSentFailedTitle => '⚠️ Ticket submission failed';

  @override
  String get ticketNoContentMessage =>
      'does not have specific support content available.';

  @override
  String get contactSupportDirectly =>
      'Please contact support directly for assistance.';

  // IP Check Screen Additional Keys
  @override
  String get vpnBenefits => 'VPN Benefits';

  @override
  String get securityRecommendations => 'Security Recommendations';

  @override
  String get youAreNotProtected => 'You are not protected';

  @override
  String get dataCanBeRead =>
      'Your data can be read by others when not using VPN';

  @override
  String get publicWifiRisks => 'Public Wi-Fi Risks';

  @override
  String get hackersCanStealInfo =>
      'Hackers can easily steal your personal information on unsecured networks';

  @override
  String get progressLabel => 'Progress';

  // Settings Section Keys
  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get supportAndLegal => 'Support & Legal';

  @override
  String get supportViaTicket => 'Support via Ticket';

  @override
  String get chooseOneOfTwoOptions => 'Choose one of the two options below:';

  @override
  String get enterExistingTicketId => 'ENTER EXISTING TICKET ID';

  @override
  String get ifYouHaveTicketFromBefore =>
      'If you already have a Ticket ID from previous contact';

  @override
  String get enterTicketIdPlaceholder => 'Enter Ticket ID (e.g., TK-12345)';

  @override
  String get sendTicketId => 'Send Ticket ID';

  @override
  String get pleaseEnterValidTicketId => 'Please enter a valid Ticket ID';

  @override
  String get orDivider => 'OR';

  @override
  String get createNewTicketId => 'CREATE NEW TICKET ID';

  @override
  String get ifYouDontHaveTicketId =>
      'If you don\'t have a Ticket ID and want to create a new support request';

  @override
  String get createNewTicket => 'Create New Ticket ID';

  @override
  String get ticketWillBeTracked =>
      'Your ticket will be tracked and you will receive updates via email.';

  @override
  String get closeButton => 'Close';

  @override
  String get createNewTicketTitle => 'Create New Ticket ID';

  @override
  String get chooseSupportTypeAndDescribe =>
      'Choose support type and describe your issue:';

  @override
  String get supportType => 'Support type:';

  @override
  String get appBugCategory => 'APP BUG';

  @override
  String get supportRequestCategory => 'SUPPORT REQUEST';

  @override
  String get suggestionCategory => 'I WANT TO SUGGEST SOMETHING';

  @override
  String get detailedContent => 'Detailed content:';

  @override
  String get describeDetailedProblem =>
      'Describe your issue or request in detail...';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get createAndSendNewTicket => 'Create and Send New Ticket ID';

  @override
  String get pleaseEnterDetailedContent => 'Please enter detailed content';

  @override
  String get creatingTicket => 'Creating ticket...';

  @override
  String get newTicketId => 'New Ticket ID: ';

  @override
  String get categoryLabel => 'Category: ';

  @override
  String get createdAndSentSuccessfully => 'Created and sent successfully!';

  @override
  String get ticketIdWillBeCreated =>
      'Ticket ID will be created and sent to your email for tracking.';

  @override
  String get contactWithoutTicket => 'Contact without Support Ticket';

  @override
  String get contactUsDirectlyThrough =>
      'Contact us directly through the following channels:';

  @override
  String get emailSupport => 'Email Support';

  @override
  String get supportEmail => 'support@x3vpn.com';

  @override
  String get liveChat => 'Live Chat';

  @override
  String get available247 => 'Available 24/7';

  @override
  String get phoneSupport => 'Phone Support';

  @override
  String get supportPhone => '+1-800-X3VPN-HELP';

  @override
  String get noteDirectContactLonger =>
      'Note: Direct contact may have longer response times.';

  @override
  String get contactWithTicketRecommended => 'Contact with support ticket';

  @override
  String get contactWithTicket => 'Contact with support ticket';

  @override
  String get contactWithoutSupportTicket => 'Contact without support ticket';

  @override
  String get directContactViaEmailChatOrPhone =>
      'Direct contact via email, chat, or phone';

  @override
  String get getPrioritySupportWithTicketTracking =>
      'Get priority support with ticket tracking';

  @override
  String get recommend => 'Recommend';

  // Session and authentication
  @override
  String get sessionExpired => 'Session expired';

  @override
  String get pleaseLoginAgain => 'Please login again';

  // Onboarding Screen
  @override
  String get onboardingTitle1 => 'Ultimate Privacy Protection';

  @override
  String get onboardingDesc1 =>
      'Shield your digital identity with military-grade encryption. Browse anonymously and keep your personal data secure from prying eyes.';

  @override
  String get onboardingTitle2 => 'Lightning-Fast Global Network';

  @override
  String get onboardingDesc2 =>
      'Connect to our worldwide server network for blazing-fast speeds. Stream, browse, and download without compromising on performance.';

  @override
  String get onboardingTitle3 => 'Zero-Log Security Promise';

  @override
  String get onboardingDesc3 =>
      'Your privacy is our priority. We never track, store, or share your online activities. Complete digital freedom guaranteed.';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get freeVpnIntroTitle => 'Your free daily VPN';

  @override
  String freeVpnIntroMessage(String duration) =>
      'The Free plan includes $duration of secure VPN usage each day. Your allowance resets daily.';

  // Device limit dialog
  @override
  String get deviceLimitDialogMessage =>
      "You've reached the device limit for X3 VPN. To continue, please confirm removing an old device.";

  @override
  String get deviceLimitBullet1 =>
      'You can re-add the old device later after removing it';

  @override
  String get deviceLimitBullet2 => 'This will not affect your account';

  @override
  String get deviceLimitNote =>
      'Note: The removed device will no longer be able to use the VPN.';

  @override
  String get deviceLimitLater => 'Later';

  @override
  String get deviceLimitUseThisDevice => 'Use this device';

  @override
  String get deviceSwitchSuccess => 'Switched to this device';

  @override
  String get deviceSwitchFailed => 'Unable to switch device';

  // Home: Free upgrade tip card
  @override
  String get upgradeTipTitle => 'Upgrade to Premium';

  @override
  String get upgradeTipBody =>
      'Unlock advanced features. Free stays truly free — no ads.';

  // Home: Free plan card
  @override
  String get freePlanDescription =>
      'Connect to a random server — free and ad-free.';

  @override
  String get changeServerShort => 'Change server';

  @override
  String get changeIpButtonLabel => 'Change IP';

  @override
  String get randomServerChangeButton => 'Random Server Change';

  @override
  String get waitPrefix => 'Wait';

  @override
  String get randomServerChangeSuccess =>
      'Successfully changed to random server!';

  @override
  String get randomServerChangeError => 'Failed to change server';

  @override
  String get waitLabel => 'Wait';

  // Server Picker UI
  @override
  String get serverPickerTitle => 'Select Server';

  @override
  String get searchServersHint => 'Search servers...';

  @override
  String get freePlanBannerTitle => 'Free Plan';

  @override
  String get freePlanBannerBody =>
      'You are using the free plan. Upgrade to Premium to unlock full features.';

  @override
  String get upgradeRequiredPremium => 'Premium required to use';

  @override
  String get fastestServerName => 'Fastest Server';

  @override
  String get serversAvailableLabel => 'servers available';

  @override
  String get autoSelectSuffix => '(auto-select)';

  @override
  String get connect => 'Connect';

  @override
  String get selected => 'Selected';

  // iOS First Time Connection Dialog
  @override
  String get iosDialogTitle => 'VPN Configuration';

  @override
  String get iosDialogDescription =>
      'To connect to our secure VPN service, you\'ll need to allow VPN configuration on your device.';

  @override
  String get iosDialogNextSteps => 'Next Steps:';

  @override
  String get iosDialogSteps =>
      '1. Tap "Allow" on the permission dialog\n2. Enter your device passcode when prompted\n3. VPN will connect automatically';

  @override
  String get iosDialogCancel => 'Cancel';

  @override
  String get iosDialogContinue => 'Continue';

  // Subscription card labels
  @override
  String get planType => 'Plan Type';

  @override
  String get freePlan => 'Free Plan';

  @override
  String get unknown => 'Unknown';

  @override
  String get neverExpires => 'Never expires';

  @override
  String get usedSuffix => 'Used';

  // Device management section
  @override
  String get deviceManagementTitle => 'Device Management';

  @override
  String get noDevicesFound => 'No devices found';

  @override
  String get addThisDevice => 'Add this device';

  @override
  String get deviceRegisteredSuccess => 'Device registered successfully';

  @override
  String get deviceRegisteredFailed => 'Failed to register device';

  @override
  String get errorRegisteringDevice => 'Error registering device';

  @override
  String get authenticationRequired => 'Authentication required';

  @override
  String get currentDeviceRemovedLoginAgain =>
      'Current device removed. Please log in again.';

  @override
  String get deviceRemovedSuccess => 'Device removed successfully';

  @override
  String get deviceRemoveFailed => 'Failed to remove device';

  @override
  String get removeDeviceTitle => 'Remove Device';

  @override
  String get confirmRemoveCurrentDevice =>
      'This is your current device. Are you sure you want to remove it? You will need to log in again after removal.';

  @override
  String get confirmRemoveDevice => 'Do you want to remove this device?';

  @override
  String get tapToCollapse => 'Tap to collapse';

  @override
  String get tapToManageDevices => 'Tap to manage devices';

  @override
  String get maximumDeviceLimitReached =>
      'Maximum device limit reached for this plan.';

  @override
  String get deviceLimitReachedRemove =>
      'Device limit reached. Remove a device to add a new one.';

  @override
  String get activeStatus => 'ACTIVE';

  @override
  String get remove => 'Remove';

  @override
  String get currentDeviceBadge => 'Current Device';

  @override
  String get switchSubscription => 'Switch Plan';

  @override
  String get availableSubscriptions => 'available subscriptions';

  @override
  String get subscriptionSwitched => 'Subscription switched successfully';

  @override
  String get subscriptionSwitchError => 'Failed to switch subscription';

  @override
  String get switchSubscriptionDisconnectTitle =>
      'Disconnect VPN to switch plans';

  @override
  String get switchSubscriptionDisconnectMessage =>
      'VPN is connected on your current plan. Switching plans will disconnect it so the app can show and connect to the servers available for the new plan.';

  @override
  String get switchSubscriptionDisconnectConfirm => 'Disconnect and switch';

  @override
  String get loginDisconnectVpnTitle => 'Disconnect VPN before signing in';

  @override
  String get loginDisconnectVpnMessage =>
      'VPN is connected on the free plan. Signing in will end that free session and disconnect VPN first, then continue with your account.';

  @override
  String get loginDisconnectVpnConfirm => 'Disconnect and sign in';

  @override
  String get loginDisconnectVpnFailed =>
      'Could not disconnect VPN. Sign-in was not started.';

  @override
  String get selectSubscription => 'Select Subscription';

  @override
  String get expiredAt => 'Expires';

  @override
  String get sharedSubscription => 'Shared with you';

  @override
  String get ownedSubscription => 'Owned by you';

  @override
  String get manageMembers => 'Manage members';

  @override
  String get leaveSubscription => 'Leave plan';

  @override
  String get leaveSubscriptionConfirmation =>
      'Leave this shared plan? Your devices on this plan will stop working immediately.';

  @override
  String memberCount(int current, int max) => '$current of $max members';

  @override
  String get addMember => 'Add member';

  @override
  String get memberEmail => 'Member email';

  @override
  String get noMembersYet => 'No shared members yet';

  @override
  String devicesCount(int count) => '$count devices';

  @override
  String removeMemberConfirmation(String email) =>
      'Remove $email from this plan? Their devices will stop working immediately.';

  @override
  String get memberAdded => 'Member added successfully';

  @override
  String get memberRemoved => 'Member removed successfully';

  @override
  String get leftSubscription => 'You left the shared plan';

  @override
  String subscriptionMemberError(String errorCode) => switch (errorCode) {
        'ERROR_CODE_AUTH_USER_NOT_EXIST' =>
          'This email is not registered with x3vpn',
        'ERROR_CODE_SUBSCRIPTION_EXIST' => 'This person is already a member',
        'ERROR_CODE_SUBSCRIPTION_REACHED_MAX_DEVICE' =>
          'This plan has reached its sharing limit',
        'ERROR_CODE_AUTH_PERMISSION_DENY' =>
          'This plan does not support sharing',
        'ERROR_CODE_SUBSCRIPTION_NOT_EXIST' =>
          'You do not have permission to manage this plan',
        'ERROR_CODE_INVALID_REQUEST' => 'The email address is invalid',
        _ => 'Could not update plan members. Please try again.',
      };

  // Humble Message Screen
  @override
  String get humbleMessageTitle => 'We might not be the best VPN...';

  @override
  String get humbleMessageSubtitle => 'But we are the most honest one';

  @override
  String get humbleMessageBody =>
      'We believe in transparency. Our free plan has limitations, but we\'re committed to providing you with a secure connection without tracking your data or showing ads. Your privacy matters to us, even on the free plan.';

  @override
  String get humbleMessageFooter =>
      'Thank you for choosing X3VPN. Every connection helps us improve our service for everyone.';

  @override
  String get thankYouButton => 'Thank you!';

  // Privacy Onboarding Screen
  @override
  String get respectYourPrivacy => 'We respect your privacy';

  @override
  String get itsSimple => 'It\'s simple';

  @override
  String get itsYourBusiness => 'It\'s your business';

  @override
  String get privacyDescription =>
      'Your data is yours. We don\'t track, log, or sell your information.';

  @override
  String get quietCornerOfTheInternet =>
      'Find your quiet corner of the internet';

  @override
  String get swipeForMore => 'Try it now';

  // Delete Account
  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountConfirmation =>
      'Are you sure you want to delete your account?';

  @override
  String get deleteAccountWarning =>
      'After deletion, you will not be able to recover your account. This action is permanent.';

  @override
  String get deletingAccount => 'Deleting account';

  @override
  String get confirmDelete => 'Confirm Delete';

  @override
  String get accountDeleted => 'Account deleted successfully';

  @override
  String get accountDeleteFailed =>
      'Failed to delete account. Please try again.';

  @override
  String get guestUserBannerTitle => 'Sign in to sync data';

  @override
  String get guestUserBannerMessage => 'You should sign in to use all features';

  @override
  String get guestUserBannerButton => 'Sign In';

  @override
  String get welcomeHome => 'Welcome home';

  @override
  String get about => 'About';

  @override
  String get support => 'Support';

  @override
  String get tryForFree => 'Try it for free';

  @override
  String get promoSpeedBanner =>
      'Browse and stream with no limits. Get up to 1Gbps super fast speed.';

  @override
  String get basicAccount => 'Basic Account';

  @override
  String get manageAccount => 'Manage Account';

  @override
  String get linkDevices => 'Link devices';

  @override
  String get vpnConnectionFailed => 'CONNECTION ERROR';

  @override
  String get vpnConnectionFailedMessage =>
      'Connection validation failed. Please try a different server.';

  @override
  String get tryDifferentServer => 'Try Different Server';

  // Windows desktop
  @override
  String get vpnNeedsAdmin =>
      'X3 VPN needs Administrator rights to create the VPN tunnel. '
      'Please restart the app as Administrator.';
  @override
  String get webCheckoutOpen => 'Subscribe on Website';
  @override
  String get webCheckoutWaiting =>
      'Complete your payment in the browser to activate the plan.';
  @override
  String get webCheckoutCheckNow => 'I have paid - Check now';
  @override
  String get webPlansUnavailable =>
      'The plan list could not be loaded. You can still subscribe on the '
      'website or redeem a code below.';
  @override
  String get redeemCodeShortcut => 'Redeem code / Support ticket';
  @override
  String privatePlanLabel(int maxMember) => 'Private · $maxMember members';
  @override
  String get perMonthSuffix => '/month';
  @override
  String get appSection => 'App';
  @override
  String get launchAtStartup => 'Start with Windows';
  @override
  String get launchAtStartupDesc => 'Launch X3 VPN when you sign in to Windows';
  @override
  String get trayOpen => 'Open X3 VPN';
  @override
  String get trayConnect => 'Connect';
  @override
  String get trayDisconnect => 'Disconnect';
  @override
  String get trayQuit => 'Quit X3 VPN';
  @override
  String get trayConnected => 'X3 VPN — Connected';
  @override
  String get trayDisconnected => 'X3 VPN — Not connected';
  @override
  String get splitTunnelingWindowsNote =>
      'Per-app split tunneling is only available on mobile. On Windows all '
      'traffic is routed through the VPN.';
}
