import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_ar.dart';
import 'app_localizations_th.dart';
import 'app_localizations_zh.dart';

abstract class AppLocalizations {
  static AppLocalizations of(BuildContext context) {
    final localization =
        Localizations.of<AppLocalizations>(context, AppLocalizations);
    if (localization != null) return localization;

    final languageCode =
        Localizations.maybeLocaleOf(context)?.languageCode.toLowerCase();
    return switch (languageCode) {
      'ar' => AppLocalizationsAr(),
      'th' => AppLocalizationsTh(),
      'vi' => AppLocalizationsVi(),
      'zh' => AppLocalizationsZh(),
      _ => AppLocalizationsEn(),
    };
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  String get welcomeToX3VPN;
  String get loginTitle;
  String get signInWithEmail;
  String get enterOtpCode;
  String get email;
  String get pleaseEnterEmail;
  String get pleaseEnterValidEmail;
  String get continueText;
  String get verifyCode;
  String get resendCode;
  String get privacyAndSecurity;
  String get termsAndPolicy;
  String get privacyPolicy;
  String get otpCode;
  String get pleaseEnterOtp;
  String get codeResentTo;
  String get otpSentTo;
  String get invalidOtp;
  String get signInToContinue;
  String get enterOtpToContinue;
  String get wrongEmail;
  String get didNotReceiveCode;
  String get resend;
  String get information;
  String get ourCommitment;
  String get termsOfService;
  String get contactUs;
  String get logout;
  String get navIpCheck;
  String get navHistory;
  String get navVpn;
  String get appAllow;
  String get navPackages;
  String get navProfile;
  String get validUntil;
  String get unProtected;
  String get protected;
  String get unProtectedDescriptions;
  String get protectedDescriptions;
  String get protectTip;
  String get navTitleSettings;
  String get splitTunnelingTitle;
  String get splitTunnelingDesc;
  String get somethingWentWrong;
  String get pleaseSubscribeFirst;

  String get confirmLogout;

  String get cancel;
  String get splitTunnelingSearch;
  String get confirm;
  String get byContinuingYouAgreeTo;
  String get termsAndConditions;
  String get orContinueWith;
  String get chooseSignInMethod;
  String get orSignInWithEmail;

  String get userName;
  String get yourPlan;
  String get settings;
  String get speedTest;
  String get speedTestInformation;
  String get speedTestServer;
  String get nearestAvailableServer;
  String get speedTestProtocol;
  String get savedTests;
  String get testFailed;
  String get testingDownload;
  String get testingUpload;
  String get testingPing;
  String get testCompleted;
  String get readyToTest;
  String get speedTestProgress;
  String get percentLabel;
  String get downloadLabel;
  String get uploadLabel;
  String get pingLabel;
  String get recentTests;
  String get startTest;
  String get stopTest;
  String get retryTest;
  String get speedTestNetworkDescription;
  String get guestAccount;
  String get account;
  String get noEmailAvailable;
  String get subscriptionActivated;
  String get premiumFeaturesReady;
  String get signInWithAppleButton;
  String get signInWithGoogleButton;
  String get vipActive;
  String get vipStandby;
  String get premiumLabel;
  String get uptimeLabel;
  String get saveChanges;
  String get redeemPremiumDescription;
  String get planInfo;

  // App White List / Split Tunneling
  String get allowAllApps;
  String get allowAllAppsDescription;
  String get allowAllAppsButton;
  String get tunnelingMode;
  String get allowAll;
  String get custom;
  String get selectedServer;
  String get tapToConnect;
  String get universalProtectionMode;
  String get universalProtectionDescription;
  String get allAppsProtectedStatus;
  String get loadingApplications;
  String get searchApplications;
  String get noApplicationsFound;
  String get tryAdjustingSearch;
  String get applicationsCount;
  String get nameAsc;
  String get nameDesc;
  String get status;
  String get selectAll;
  String get deselectAll;
  String get splitTunnelingHelp;
  String get splitTunnelingHelpDescription;
  String get gotIt;
  String get settingsSaved;
  String get pleaseDisconnectToVPNFirst;
  String get disconnectVpn;
  String get vpnConnectFailed;
  String get freeVpnQuotaExceededTitle;
  String get freeVpnQuotaExceededMessage;
  String get vpnDisconnectFailed;
  String get vpnServersLoadFailed;
  String get vpnMissingData;
  String get maxDeviceReached;
  String get and;
  String get failedRedeem;
  String get invalidAccount;
  String get deviceRegistrationFailed;
  String get devices;
  String get redeemSuccess;
  String get redeemCodeHasAlreadyBeenUsed;
  String get redeemCodeInvalid;

  String get tryAdjustingYourSearchTerms;
  String get noServersFound;

  // Session and authentication
  String get sessionExpired;
  String get pleaseLoginAgain;

  // Onboarding Screen
  String get onboardingTitle1;
  String get onboardingDesc1;
  String get onboardingTitle2;
  String get onboardingDesc2;
  String get onboardingTitle3;
  String get onboardingDesc3;
  String get onboardingBack;
  String get onboardingNext;
  String get onboardingGetStarted;
  String get onboardingSkip;
  String get freeVpnIntroTitle;
  String freeVpnIntroMessage(String duration);

  String get initializingSec;
  String get sendingRequest;
  String get checkingYourIP;
  String get checkingYourInternet;
  String get completed;

  // IP Check Screen
  String get ipCheckTitle;
  String get yourIpAddress;
  String get copyIp;
  String get ipCopied;
  String get analyzingConnection;
  String get analyzingConnectionDesc;
  String get connectionError;
  String get refreshConnection;
  String get stepCheckingIp;
  String get stepCheckingLocation;
  String get stepCheckingSpeed;
  String get stepCheckingSecurity;
  String get stepComplete;
  String get howWeProtectYou;
  String get howWeProtectYouDesc;
  String get safeOnPublicWifi;
  String get safeOnPublicWifiDesc;
  String get errorFetchingIp;
  String get tryAgain;
  String get connectionTimeout;
  String get networkError;
  String get youAreProtected;
  String get connectionNotSecure;
  String get errorOccurred;
  String get cannotConnectService;
  String get checkAgain;
  String get connectionAnalysis;
  String get liveAnalysis;
  String get securityStatus;
  String get analysisProgress;
  String get connectionFailed;
  String get retry;

  // Purchase Screen
  String get chooseYourProtectionPlan;
  String get noCommitmentRequired;
  String get cancelAnytime;
  String get subscriptionWillAutoRenew;
  String get subscriptionInfo;
  String get startSubscription;
  String get restore;
  String get mostPopular;
  String get yearlyPlan;
  String get sixMonthPlan;
  String get monthlyPlan;
  String get days;
  String get perMonth;
  String get loadingPackageInfo;

  // Purchase flow messages
  String get purchaseConfirmation;
  String get purchaseConfirmationMessage;
  String get confirmPurchase;
  String get cancelPurchase;
  String get processingPayment;
  String get pleaseWaitWhileWeProcess;
  String get purchaseSuccess;
  String get purchaseSuccessMessage;
  String get purchaseError;
  String get userCancelledPayment;
  String get purchaseNetworkError;
  String get storeError;
  String get unknownPurchaseError;

  // Restore functionality
  String get restoring;
  String get restoreSuccess;
  String get restoreSuccessMessage;
  String get restoreNoTransactions;
  String get restoreNoTransactionsMessage;
  String get restoreError;
  String get restoreNetworkError;
  String get restoreStoreError;
  String get restoreServiceUnavailable;

  // Security and trust
  String get securePaymentByApple;
  String get alreadySubscribed;
  String get alreadySubscribedMessage;
  String get enjoyPremiumFeatures;

  // Legal links
  String get privacyPolicyLink;
  String get termsOfServiceLink;
  String get cannotOpenLink;

  // Package details
  String get packageName;
  String get duration;
  String get price;
  String get discount;
  String get confirmPurchaseQuestion;

  // Home Screen Messages
  String get pleaseLoginFirstToChangeServer;
  String get changeServerSuccessfully;
  String get errorPrefix;
  String get statusActive;
  String get statusStandby;
  String get changeServerButton;
  String get changeVpnServerLabel;

  // Creative Success Messages
  String get loadingDialogMessage;
  String get serverChangeSuccessMessage;
  String get serverChangeErrorTitle;
  String get serverChangeErrorMessage;
  String get loginRequiredTitle;
  String get loginRequiredMessage;

  // Ticket Support Messages
  String get ticketIdLabel;
  String get ticketSentSuccessfully;
  String get ticketResponseMessage;
  String get ticketSentFailedTitle;
  String get ticketNoContentMessage;
  String get contactSupportDirectly;

  // IP Check Screen Additional Keys
  String get vpnBenefits;
  String get securityRecommendations;
  String get youAreNotProtected;
  String get dataCanBeRead;
  String get publicWifiRisks;
  String get hackersCanStealInfo;
  String get progressLabel;

  // Settings Section Keys
  String get appearance;
  String get theme;
  String get themeLight;
  String get themeDark;
  String get themeSystem;
  String get supportAndLegal;
  String get supportViaTicket;
  String get chooseOneOfTwoOptions;
  String get enterExistingTicketId;
  String get ifYouHaveTicketFromBefore;
  String get enterTicketIdPlaceholder;
  String get sendTicketId;
  String get pleaseEnterValidTicketId;
  String get orDivider;
  String get createNewTicketId;
  String get ifYouDontHaveTicketId;
  String get createNewTicket;
  String get ticketWillBeTracked;
  String get closeButton;
  String get createNewTicketTitle;
  String get chooseSupportTypeAndDescribe;
  String get supportType;
  String get appBugCategory;
  String get supportRequestCategory;
  String get suggestionCategory;
  String get detailedContent;
  String get describeDetailedProblem;
  String get cancelButton;
  String get createAndSendNewTicket;
  String get pleaseEnterDetailedContent;
  String get creatingTicket;
  String get newTicketId;
  String get categoryLabel;
  String get createdAndSentSuccessfully;
  String get ticketIdWillBeCreated;
  String get contactWithoutTicket;
  String get contactUsDirectlyThrough;
  String get emailSupport;
  String get supportEmail;
  String get liveChat;
  String get phoneSupport;
  String get supportPhone;
  String get available247;
  String get noteDirectContactLonger;
  String get contactWithTicketRecommended;
  String get recommend;
  String get getPrioritySupportWithTicketTracking;
  String get contactWithoutSupportTicket;
  String get directContactViaEmailChatOrPhone;
  String get contactWithTicket;

  // Device limit dialog
  String get deviceLimitDialogMessage;
  String get deviceLimitBullet1;
  String get deviceLimitBullet2;
  String get deviceLimitNote;
  String get deviceLimitLater;
  String get deviceLimitUseThisDevice;
  String get deviceSwitchSuccess;
  String get deviceSwitchFailed;

  // Home: Free upgrade tip card
  String get upgradeTipTitle;
  String get upgradeTipBody;

  // Home: Free plan card
  String get freePlanDescription;
  String get changeServerShort;
  String get changeIpButtonLabel;
  String get waitLabel;
  String get randomServerChangeButton;
  String get waitPrefix;
  String get randomServerChangeSuccess;
  String get randomServerChangeError;

  // Connection status
  String get connectingToServer;

  // Server Picker UI
  String get serverPickerTitle;
  String get searchServersHint;
  String get freePlanBannerTitle;
  String get freePlanBannerBody;
  String get upgradeRequiredPremium;
  String get fastestServerName;
  String get serversAvailableLabel;
  String get autoSelectSuffix;
  String get connect;
  String get selected;

  // iOS First Time Connection Dialog
  String get iosDialogTitle;
  String get iosDialogDescription;
  String get iosDialogNextSteps;
  String get iosDialogSteps;
  String get iosDialogCancel;
  String get iosDialogContinue;

  // Subscription card labels
  String get planType;
  String get freePlan;
  String get unknown;
  String get neverExpires;
  String get usedSuffix;

  // Device management section
  String get deviceManagementTitle;
  String get tapToCollapse;
  String get tapToManageDevices;
  String get maximumDeviceLimitReached;
  String get deviceLimitReachedRemove;
  String get activeStatus;
  String get noDevicesFound;
  String get addThisDevice;
  String get deviceRegisteredSuccess;
  String get deviceRegisteredFailed;
  String get errorRegisteringDevice;
  String get authenticationRequired;
  String get currentDeviceRemovedLoginAgain;
  String get deviceRemovedSuccess;
  String get deviceRemoveFailed;
  String get removeDeviceTitle;
  String get confirmRemoveCurrentDevice;
  String get confirmRemoveDevice;
  String get remove;
  String get currentDeviceBadge;

  // Subscription selector
  String get switchSubscription;
  String get availableSubscriptions;
  String get subscriptionSwitched;
  String get subscriptionSwitchError;
  String get switchSubscriptionDisconnectTitle;
  String get switchSubscriptionDisconnectMessage;
  String get switchSubscriptionDisconnectConfirm;
  String get loginDisconnectVpnTitle;
  String get loginDisconnectVpnMessage;
  String get loginDisconnectVpnConfirm;
  String get loginDisconnectVpnFailed;
  String get selectSubscription;
  String get expiredAt;
  String get sharedSubscription;
  String get ownedSubscription;
  String get manageMembers;
  String get leaveSubscription;
  String get leaveSubscriptionConfirmation;
  String memberCount(int current, int max);
  String get addMember;
  String get memberEmail;
  String get noMembersYet;
  String devicesCount(int count);
  String removeMemberConfirmation(String email);
  String get memberAdded;
  String get memberRemoved;
  String get leftSubscription;
  String subscriptionMemberError(String errorCode);

  // Humble Message Screen
  String get humbleMessageTitle;
  String get humbleMessageSubtitle;
  String get humbleMessageBody;
  String get humbleMessageFooter;
  String get thankYouButton;

  // Privacy Onboarding Screen
  String get respectYourPrivacy;
  String get itsSimple;
  String get itsYourBusiness;
  String get privacyDescription;
  String get quietCornerOfTheInternet;
  String get swipeForMore;

  // Delete Account
  String get deleteAccount;
  String get deleteAccountConfirmation;
  String get deleteAccountWarning;
  String get deletingAccount;
  String get confirmDelete;
  String get accountDeleted;
  String get accountDeleteFailed;

  // Guest User Banner
  String get guestUserBannerTitle;
  String get guestUserBannerMessage;
  String get guestUserBannerButton;

  // Account hub
  String get welcomeHome;
  String get about;
  String get support;
  String get tryForFree;
  String get promoSpeedBanner;
  String get basicAccount;
  String get manageAccount;
  String get linkDevices;

  // Connection validation
  String get vpnConnectionFailed;
  String get vpnConnectionFailedMessage;
  String get tryDifferentServer;

  // Windows desktop
  String get vpnNeedsAdmin;
  String get webCheckoutOpen;
  String get webCheckoutWaiting;
  String get webCheckoutCheckNow;
  String get webPlansUnavailable;
  String get redeemCodeShortcut;
  String privatePlanLabel(int maxMember);
  String get perMonthSuffix;
  String get appSection;
  String get launchAtStartup;
  String get launchAtStartupDesc;
  String get trayOpen;
  String get trayConnect;
  String get trayDisconnect;
  String get trayQuit;
  String get trayConnected;
  String get trayDisconnected;
  String get splitTunnelingWindowsNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['ar', 'en', 'th', 'vi', 'zh'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final String name =
        locale.countryCode == null || locale.countryCode!.isEmpty
            ? locale.languageCode
            : locale.toString();
    final String localeName = Intl.canonicalizedLocale(name);
    Intl.defaultLocale = localeName;

    switch (locale.languageCode) {
      case 'ar':
        return AppLocalizationsAr();
      case 'th':
        return AppLocalizationsTh();
      case 'vi':
        return AppLocalizationsVi();
      case 'zh':
        return AppLocalizationsZh();
      default:
        return AppLocalizationsEn();
    }
  }

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalizations> old) => false;
}
