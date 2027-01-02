// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Defyx VPN';

  @override
  String get headerTitleFirst => 'D';

  @override
  String get headerTitleRest => 'efyx';

  @override
  String get splashSubtitle =>
      'Crafted for secure internet access,\ndesigned for everyone, everywhere';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get connecting => 'Connecting';

  @override
  String connectingVia(String groupName) {
    return 'CONNECTING VIA $groupName';
  }

  @override
  String get switchingMethod => 'SWITCHING METHOD';

  @override
  String get speedTest => 'Speed Test';

  @override
  String get download => 'DOWNLOAD';

  @override
  String get upload => 'UPLOAD';

  @override
  String get ping => 'PING';

  @override
  String get latency => 'LATENCY';

  @override
  String get jitter => 'JITTER';

  @override
  String get packetLoss => 'P.LOSS';

  @override
  String get tapHere => 'TAP HERE';

  @override
  String get settings => 'Settings';

  @override
  String get introduction => 'Introduction';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsAndConditions => 'Terms & Conditions';

  @override
  String get ourWebsite => 'Our Website';

  @override
  String get marketplace => 'Marketplace';

  @override
  String get support => 'Support';

  @override
  String get telegramBot => 'Telegram Bot';

  @override
  String get sourceCode => 'Source code';

  @override
  String get openSourceLicenses => 'Open source licenses';

  @override
  String get betaCommunity => 'Beta Community';

  @override
  String get close => 'Close';

  @override
  String get copyLogs => 'Copy Logs';

  @override
  String get logsCopied => 'Logs copied to clipboard';

  @override
  String get appLogs => 'Logs';

  @override
  String get appLogsEmpty => 'No logs yet.';

  @override
  String get autoRefresh => 'Auto-refresh';

  @override
  String get clear => 'Clear';

  @override
  String get quickMenu => 'Quick Menu';

  @override
  String get noInternet => 'No Internet';

  @override
  String get error => 'Error';

  @override
  String get loading => 'Loading';

  @override
  String get analyzing => 'Analyzing';

  @override
  String get mbps => 'Mbps';

  @override
  String get ms => 'ms';

  @override
  String get language => 'Language';

  @override
  String get tips => 'TIPS';

  @override
  String get english => 'English';

  @override
  String get chinese => '中文 (Chinese)';

  @override
  String get persian => 'Persian';

  @override
  String get russian => 'Russian';

  @override
  String get gotIt => 'Got it';

  @override
  String get learnMore => 'LEARN MORE';

  @override
  String get defyxGoal =>
      'The goal of Defyx is to ensure secure access to public information and provide a free browsing experience.';

  @override
  String get statusIsChilling => 'is chilling.';

  @override
  String get statusIs => 'is';

  @override
  String get statusFailed => 'failed.';

  @override
  String get statusHas => 'has';

  @override
  String get statusIsReturning => 'is returning';

  @override
  String get statusToStandbyMode => 'to standby mode.';

  @override
  String get statusPluggingIn => 'plugging in ...';

  @override
  String get statusPoweredUp => 'powered up';

  @override
  String get statusDoingScience => 'doing science ...';

  @override
  String get statusExitedMatrix => 'exited the matrix';

  @override
  String get statusSorry => 'we\'re sorry :(';

  @override
  String get statusConnectAlready => 'Connect already';

  @override
  String get statusTestingSpeed => 'testing speed ...';

  @override
  String get statusIsReady => 'is ready';

  @override
  String get statusIsInTrouble => 'is in trouble.';

  @override
  String get statusDXcoreDown => 'DXcore down.';

  @override
  String get statusToSpeedTest => 'to speed test';

  @override
  String get statusYoursToShape => 'yours to shape';

  @override
  String get settingsConnectionMethod => 'CONNECTION METHOD';

  @override
  String get settingsEscapeMode => 'ESCAPE MODE';

  @override
  String get settingsDestination => 'DESTINATION';

  @override
  String get settingsSplitTunnel => 'SPLIT TUNNEL';

  @override
  String get settingsKillSwitch => 'KILL SWITCH';

  @override
  String get settingsDeepScan => 'DEEP SCAN';

  @override
  String get settingsIncluded => 'INCLUDED';

  @override
  String get splitTunnelPreferences => 'Preferences';

  @override
  String get splitTunnelModeOff => 'OFF';

  @override
  String get splitTunnelModeExclude => 'EXCLUDE SELECTED';

  @override
  String get splitTunnelModeOnly => 'ONLY SELECTED';

  @override
  String get splitTunnelReconnectNote =>
      'changes to the split tunneling settings will take effect after connecting or reconnecting.';

  @override
  String get splitTunnelTabAddresses => 'ADDRESSES';

  @override
  String get splitTunnelTabApps => 'APPS';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get splitTunnelSearch => 'Search';

  @override
  String get splitTunnelOptions => 'OPTIONS';

  @override
  String get splitTunnelImportApps => 'Import';

  @override
  String get splitTunnelExportApps => 'Export';

  @override
  String get splitTunnelAppsCopied => 'Settings copied';

  @override
  String get splitTunnelAppsImported => 'Settings imported';

  @override
  String get splitTunnelAppsClipboardEmpty => 'No list on clipboard';

  @override
  String get splitTunnelAppsClipboardFailed => 'Clipboard unavailable';

  @override
  String get splitTunnelAppsParseFailed => 'Can\'t import this list';

  @override
  String get splitTunnelAddressHint => 'type here ...';

  @override
  String get splitTunnelInvalidDomain =>
      'enter a valid domain, e.g. example.com';

  @override
  String get splitTunnelInvalidGeoip =>
      'enter a country code, IP address or CIDR range, e.g. ir, 8.8.8.8 or 10.0.0.0/8';

  @override
  String get splitTunnelAppHint => 'type or route it ...';

  @override
  String get splitTunnelBrowseFile => 'Choose a file';

  @override
  String get splitTunnelBrowseFolder => 'Choose a folder';

  @override
  String get splitTunnelNoApps => 'No apps found';

  @override
  String get splitTunnelTabCountry => 'COUNTRIES';

  @override
  String get splitTunnelGeoSitesEmpty => 'No countries found';

  @override
  String get splitTunnelGeoSitesLoadFailed =>
      'Couldn\'t load the countries. Check your internet and try again.';

  @override
  String get splitTunnelGeoSitesRetry => 'Try again';

  @override
  String get settingsExcluded => 'EXCLUDED';

  @override
  String get settingsAtLeastOneCoreRequired =>
      'At least one core must remain enabled';

  @override
  String get settingsResetToDefault => 'RESET';

  @override
  String get settingsAppGroup => 'APP';

  @override
  String get settingsHealthChecks => 'Health checks';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsAutoDetect => 'Auto Detect';

  @override
  String get settingsHapticFeedback => 'Haptic Feedback';

  @override
  String get offlineFlowlineMessage =>
      'Flowline updates have been paused because the offline version is currently being used.';

  @override
  String get offlineFlowlineUndo => 'UNDO';

  @override
  String get updateAvailable => 'Update available';

  @override
  String get updateRequired => 'Update required';

  @override
  String get updateOptionalMessage =>
      'To get the most out of the app and enjoy the latest improvements, please update to the newest version.';

  @override
  String get updateRequiredMessage =>
      'To continue using Defyx, please update to the latest version. This update includes critical improvements and is required for app functionality.';

  @override
  String updateDownloadSize(String size) {
    return 'Download size: $size MB';
  }

  @override
  String get updateDownloading =>
      'Downloading the update. We\'ll let you know when it\'s ready.';

  @override
  String updateDownloadProgress(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get updateReadyToInstall =>
      'Update downloaded. Restart Defyx to install it.';

  @override
  String get updateRestart => 'Restart';

  @override
  String get updateNow => 'Update now';

  @override
  String get notNow => 'Not now';

  @override
  String get updateMethods => 'Update Methods';

  @override
  String get importConfig => 'Import Config';

  @override
  String get configImportDone => 'Your config is in the list now.';

  @override
  String get configImportEmpty =>
      'This file has no active config, only the built-in methods.';

  @override
  String get configImportFailed =>
      'This file can\'t be opened. Download it again and retry.';

  @override
  String get importedConfigsNotice =>
      'You imported configs from a file. When you use them, their owner sees this device in their list.';

  @override
  String get importedConfigsRemove => 'REMOVE';

  @override
  String get importedConfigsDeviceLimit =>
      'This plan is already used on as many devices as it allows, so its configs were removed from your list.';

  @override
  String get importedConfigsDeviceRemoved =>
      'The owner of these configs removed your device, so they were removed from your list.';

  @override
  String get importedConfigsRemoveQuestion =>
      'Remove the imported configs? To use them again, you need the file.';

  @override
  String get synchronization => 'Synchronization';

  @override
  String get settingsDonation => 'Donation';

  @override
  String get settingsDonationDescription =>
      'Help us break down the walls of digital censorship and internet filtering.';

  @override
  String get settingsTrainingCenter => 'Training center';

  @override
  String get settingsTrainingCenterDescription =>
      'Learn how to use DefyxVPN through our YouTube tutorials.';

  @override
  String get authenticationRequired => 'Authentication Required';

  @override
  String get premiumLoginDescription =>
      'To access your Premium subscription(s), you need to login or create an account through the Defyx website.';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'example@domain.com';

  @override
  String get emailValidation => 'Please enter your email';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get passwordValidation => 'Please enter your password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get login => 'Login';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get signUp => 'Sign up';

  @override
  String get loginFailed =>
      'Login failed. Please check your credentials and try again.';

  @override
  String get loginServerUnreachable =>
      'Our server can\'t be reached. Check your internet, or connect first and then log in.';

  @override
  String get loginSuccess => 'Login successful!';

  @override
  String get code => 'Code';

  @override
  String get codeHint => 'Enter your access code';

  @override
  String get codeValidation => 'Please enter your code';

  @override
  String get premiumLoginByCodeDescription =>
      'To access your Premium subscription(s), enter the access code provided to you.';

  @override
  String get havingTrouble => 'Having trouble?';

  @override
  String get signedInAs => 'You are currently signed in with the email address';

  @override
  String signedInAsGuest(String account) {
    return 'You are currently signed in with a $account.';
  }

  @override
  String get guestAccount => 'guest account';

  @override
  String get premiumImportDescription =>
      'If your Premium subscriptions cannot be loaded due to internet restrictions and you\'re unable to connect using the available methods, you can import the file obtained from the Marketplace into the app.';

  @override
  String accountPlanValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String accountPlanLocations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count locations',
      one: '1 location',
    );
    return '$_temp0';
  }

  @override
  String get accountNoActivePlan => 'No active plan found.';

  @override
  String get accountSeePlans => 'See plans';

  @override
  String get planningToExit => 'Planning to exit?';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutSuccess => 'Signed out successfully!';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirmation =>
      'Your account will be permanently deleted, along with any active Premium plan and your wallet balance. This can\'t be undone, and we can\'t restore it.';

  @override
  String get deleteAccountSuccess => 'Account deleted successfully.';

  @override
  String get deleteAccountFailed => 'Account deletion failed';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String deleteAccountTypeToConfirm(String word) {
    return 'To confirm, type $word below.';
  }

  @override
  String get deleteAccountConfirmWord => 'DELETE';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutConfirmation =>
      'You\'ll need to sign in again to use your Premium connection methods on this device.';

  @override
  String get settingsMarketplace => 'PREMIUM';

  @override
  String get marketplaceDescription =>
      'Get premium VPN access with\nfast and reliable connections.';

  @override
  String get loggedIn => 'LOGGED IN';

  @override
  String get loginOrRegister => 'LOGIN OR REGISTER';

  @override
  String get premiumActive => 'PREMIUM ACTIVE';

  @override
  String get premiumFromFileNote =>
      'You\'re using Premium from a file. Sign in only if it\'s your own account.';

  @override
  String get loginByCode => 'Login by code';

  @override
  String get backToLoginByEmail => 'Back to login by email';

  @override
  String get connectionRequired => 'Connection Required';

  @override
  String get connectionRequiredDescription =>
      'To complete a secure login or registration process, you must first establish a connection using one of the available connection methods.';

  @override
  String get speedTestFailed => 'Speed test failed. Please try again.';

  @override
  String get speedTestConnectionUnstable =>
      'Your connection seems slow or unstable.';

  @override
  String speedTestMayUse(int megabytes) {
    return 'Uses up to about $megabytes MB';
  }

  @override
  String speedTestUsed(int megabytes) {
    return 'This test used about $megabytes MB';
  }

  @override
  String get tvHoldOkToReorder => 'Hold OK to reorder';

  @override
  String get tvMoveModeHint => '▲ ▼ to move · OK to finish';

  @override
  String get channelInviteTitle => 'Join our Telegram channel';

  @override
  String get channelInviteMessage =>
      'We post new versions, updates on internet disruptions and tips there. It\'s the official Defyx channel, so you always know where to get the original app.';

  @override
  String get channelInviteOpen => 'Open the channel';

  @override
  String get channelInviteDismiss => 'No thanks';

  @override
  String get privateDnsTitle => 'Private DNS is on';

  @override
  String privateDnsMessage(String host) {
    return 'Your phone sends its DNS lookups to $host. If websites do not open while you are connected, set Private DNS to Automatic or Off in your network settings.';
  }

  @override
  String get privateDnsOpenSettings => 'Open settings';

  @override
  String get privateDnsDismiss => 'Not now';

  @override
  String get unofficialCopyTitle => 'This isn\'t the original Defyx';

  @override
  String get unofficialCopyMessage =>
      'We didn\'t make this copy, so we can\'t tell what was changed in it or whether it\'s safe. The original is free.';

  @override
  String get unofficialCopyBlocked =>
      'This copy isn\'t safe, so we stopped it from connecting. The original is free.';

  @override
  String get unofficialCopyFromGithub => 'From GitHub:';

  @override
  String get unofficialCopyGithubSteps =>
      'download the file now, delete this copy, then open the file.';

  @override
  String get unofficialCopyFromPlay => 'From Google Play:';

  @override
  String get unofficialCopyPlaySteps =>
      'delete this copy first, then install Defyx.';

  @override
  String get unofficialCopyDownload => 'Download from GitHub';

  @override
  String get unofficialCopyOpenPlay => 'Open Google Play';

  @override
  String get unofficialCopyLater => 'Later';

  @override
  String get unofficialCopyDismiss => 'Close';

  @override
  String get marketplaceInfoDescription =>
      'This premium subscription was purchased directly from Defyx.';

  @override
  String get marketplaceInfoRemainingData => 'Remaining data';

  @override
  String get marketplaceInfoRemainingTime => 'Remaining time';

  @override
  String get marketplaceInfoGigabytes => 'GB';

  @override
  String get marketplaceInfoMegabytes => 'MB';

  @override
  String get marketplaceInfoDays => 'Days';

  @override
  String get marketplaceInfoUsageError =>
      'Could not load your usage. Check your connection and try again.';

  @override
  String get marketplaceInfoRetry => 'Retry';

  @override
  String get marketplaceInfoJumpDescription =>
      'Switch server without changing location.';

  @override
  String get marketplaceInfoJumpNoServer =>
      'There\'s no other server in this country right now. Try another country or method.';

  @override
  String get marketplaceInfoJump => 'Jump';

  @override
  String get marketplaceInfoJumpSuccess => 'Server switched successfully.';

  @override
  String get marketplaceInfoJumpFailed => 'Could not switch server';

  @override
  String get jumpDisconnectTitle => 'VPN will be disconnected';

  @override
  String get jumpDisconnectMessage =>
      'Switching server disconnects your VPN. Do you want to continue?';

  @override
  String get jumpDisconnectConfirm => 'Yes, switch server';

  @override
  String get privacyNoticeTitle => 'Privacy Notice';

  @override
  String get privacyNoticeIntro => 'What DefyxVPN sends, and where:';

  @override
  String get privacyNoticeConnection =>
      'When the app starts and when you connect, it fetches connection settings and looks up your internet provider from your IP address, using DefyxVPN\'s servers and IP lookup services such as freeipapi.com and ip.sb. Your account details are sent when you sign in to Premium.';

  @override
  String get privacyNoticeTelemetry =>
      'Usage statistics and crash reports go to Google Firebase. They include your internet provider\'s name, the connection method and the country of the VPN exit. To stop this, turn off Share Diagnostics in Settings › Privacy. On Windows and Linux, DefyxVPN forwards crash diagnostics to Cloud Firestore.';

  @override
  String get privacyNoticeTelemetryOptIn =>
      'Only if you allow it below: usage statistics and crash reports go to Google Firebase. They include your internet provider\'s name, the connection method and the country of the VPN exit. On Windows and Linux, DefyxVPN forwards crash diagnostics to Cloud Firestore.';

  @override
  String get privacyNoticeShareDiagnostics =>
      'Share usage statistics and crash reports';

  @override
  String get privacyNoticeChangeLater =>
      'You can change this at any time in Settings › Privacy.';

  @override
  String get privacyNoticeAds =>
      'Ads come from Google AdMob, which may ask for your consent to personalize them.';

  @override
  String get privacyNoticeSpeedTest =>
      'Speed test results go to Cloudflare when you run a test.';

  @override
  String get privacyNoticeUsageCount =>
      'Once a day while you\'re connected, the app sends DefyxVPN\'s servers an anonymous count: the platform and whether it\'s a TV, the app version, where you got the app, on Android the key it was signed with, and whether you share usage statistics. No identifier, account or IP address is kept; it only tells us how many people use DefyxVPN and which copies of the app are ours. A copy that isn\'t ours also sends its app name and package name.';

  @override
  String get privacyNoticeOwnTraffic =>
      'While the VPN is connected, the app sends its own connections through it as well, apart from those that set up the VPN.';

  @override
  String get privacyNoticeLocal =>
      'Your internet provider\'s name is also kept on this device to speed up later connections.';

  @override
  String get privacyNoticeVpnProfile =>
      'By continuing, you agree to install the VPN profile.';

  @override
  String get privacyNoticeGotIt => 'Got it';

  @override
  String get settingsShareDiagnostics => 'Share Diagnostics';

  @override
  String get settingsShareDiagnosticsNote =>
      'Usage statistics and crash reports, with your internet provider\'s name, the connection method and the exit country.';

  @override
  String get adTapToLearnMore => 'Tap to learn more';

  @override
  String get adClickToLearnMore => 'Click to learn more';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumTabAccount => 'ACCOUNT';

  @override
  String get premiumTabPlans => 'PLANS';

  @override
  String get premiumTabWallet => 'WALLET';

  @override
  String get premiumTabSupport => 'SUPPORT';

  @override
  String get selectPlanDuration =>
      'Select the plan duration you\'d like to purchase:';

  @override
  String get premiumPlansLoadFailed =>
      'Couldn\'t load the plans. Check your internet and try again.';

  @override
  String get premiumPlansRetry => 'Try again';

  @override
  String creditsPrice(String price) {
    return '$price Credits';
  }

  @override
  String creditsPriceRange(String min, String max) {
    return '$min – $max Credits';
  }

  @override
  String get premiumChooseDevices => 'How many devices?';

  @override
  String premiumDeviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devices',
      one: '1 device',
    );
    return '$_temp0';
  }

  @override
  String premiumDataVolume(String gb) {
    return '$gb GB';
  }

  @override
  String get premiumUnlimitedData => 'Unlimited';

  @override
  String premiumDeviceOption(String devices, String volume) {
    return '$devices, $volume';
  }

  @override
  String get choose => 'Choose';

  @override
  String get payNow => 'Pay Now';

  @override
  String get whatYoullGet => 'What You\'ll Get';

  @override
  String get months => 'Months';

  @override
  String get subscriptionSuccess => 'Successfully subscribed to the plan!';

  @override
  String get selectTopUpAmount => 'Please select the wallet top-up amount:';

  @override
  String get paymentSuccessful => 'Payment Successful';

  @override
  String get walletToppedUp => 'Your wallet has been topped up';

  @override
  String get continueAction => 'Continue';

  @override
  String get purchaseCredits => 'Purchase credits';

  @override
  String get back => 'Back';

  @override
  String get selectAmount => 'Please select an amount';

  @override
  String get balance => 'BALANCE';

  @override
  String get topUp => 'Top up';

  @override
  String get registerToAccessPremium =>
      'You need to register to access premium features.';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get goToLoginSection => 'Go to login section';

  @override
  String get easyLogin => 'Easy Login';

  @override
  String get needHelp => 'Need Help?';

  @override
  String get supportContactDescription =>
      'Contact our support team through the following channels:';

  @override
  String get telegram => 'Telegram';

  @override
  String get website => 'Website';

  @override
  String get settingsMethodsPremium => 'PREMIUM';

  @override
  String get settingsMethodsMarket => 'MARKET';

  @override
  String get settingsMethodsBuiltIn => 'BUILT-IN';

  @override
  String get settingsMethodsRewards => 'REWARDS';

  @override
  String settingsMethodsOnCount(int active, int total) {
    return '$active of $total';
  }

  @override
  String settingsMethodsBySeller(String seller) {
    return 'by $seller';
  }

  @override
  String settingsMethodsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get settingsMethodsExpired => 'Expired';

  @override
  String get settingsMethodsSubscription => 'Subscription';

  @override
  String get settingsMethodsBestFirst => 'Sorted by best connection';

  @override
  String get settingsMethodsFastestFirst => 'Sorted by speed';

  @override
  String get premiumLandingHeadline => 'UNLOCK';

  @override
  String get premiumLandingSubheadline => 'More Possibilities';

  @override
  String get premiumLandingDescription =>
      'Get exclusive access to dedicated servers, preferred locations, an ad-free experience, priority answers from our AI assistant, and support from our team';

  @override
  String get premiumLandingDescriptionNoAssistant =>
      'Get exclusive access to dedicated servers, preferred locations, an ad-free experience, and support from our team';

  @override
  String get premiumFeatureDedicatedServers => 'DEDICATED SERVERS';

  @override
  String get premiumFeatureAdFree => 'AD-FREE';

  @override
  String get premiumFeatureChooseLocation => 'CHOOSE YOUR LOCATION';

  @override
  String get premiumFeatureHigherSpeeds => 'HIGHER SPEEDS';

  @override
  String get premiumFeatureFewerDrops => 'FEWER DROPS';

  @override
  String get premiumFeatureSeveralDevices => 'SEVERAL DEVICES AT ONCE';

  @override
  String get premiumUnlockAccess => 'UNLOCK ACCESS';

  @override
  String get premiumLetsExplore => 'LET\'S EXPLORE';

  @override
  String get premiumUserArea => 'USER AREA';

  @override
  String get premiumLandingHeadlineActive => 'UNLOCKED';

  @override
  String get premiumLandingDescriptionActive =>
      'Your Premium subscription is active. Enjoy dedicated servers, preferred locations, an ad-free experience, and support from our AI assistant and team';

  @override
  String get premiumLandingDescriptionActiveNoAssistant =>
      'Your Premium subscription is active. Enjoy dedicated servers, preferred locations, an ad-free experience, and support from our team';

  @override
  String get nextConfigAction => 'NEXT';

  @override
  String nextConfig(String action) {
    return '$action CONFIG';
  }

  @override
  String get configNavOr => 'OR';

  @override
  String get configNavGroup => 'GROUP';

  @override
  String get configNavPrevious => 'PRV';

  @override
  String get configNavNextConfig => 'Next config';

  @override
  String get configNavPreviousConfig => 'Previous config';

  @override
  String get configNavNextGroup => 'Next group';

  @override
  String get configNavPreviousGroup => 'Previous group';

  @override
  String get assistantTitle => 'Defyx Assistant';

  @override
  String get assistantGreeting =>
      'Describe your issue in one message: what\'s wrong, what you\'ve tried, and which connection method you use. One complete message gets you the best answer, fastest.';

  @override
  String get assistantInputHint => 'Your whole question, in one message…';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantTyping => 'Typing…';

  @override
  String get assistantHeld =>
      'This needs a person from our team. Open a ticket and they\'ll answer you here.';

  @override
  String get assistantForwarded =>
      'We sent your message to support. Check back here for a reply. It may take some time.';

  @override
  String get assistantBusy =>
      'I\'m busy right now. Try again in a minute, or open a ticket.';

  @override
  String get assistantFailed =>
      'I couldn\'t answer right now. Try again later, or open a ticket.';

  @override
  String get assistantSolved => 'Solved';

  @override
  String get assistantNotSolved => 'Not solved, open a ticket';

  @override
  String get assistantOpenTicket => 'Open a ticket';

  @override
  String get assistantThanks => 'Glad it helped!';

  @override
  String assistantTicketOpened(int id, String title) {
    return 'Ticket #$id opened: $title';
  }

  @override
  String assistantTicketClosed(int id) {
    return 'Ticket #$id is closed.';
  }

  @override
  String get assistantTicketBanner =>
      'Our support team has your ticket. Messages you send now go to them, and their answers show up here.';

  @override
  String get assistantSupportTeam => 'Support team';

  @override
  String get assistantPreparing => 'Getting the chat ready…';

  @override
  String get assistantStartFailed =>
      'The chat couldn\'t start. Check your connection and try again.';

  @override
  String get assistantRetry => 'Try again';

  @override
  String get assistantOff =>
      'The chat isn\'t available right now. You can still write to us with the ticket form.';

  @override
  String get assistantOpenForm => 'Open the ticket form';

  @override
  String get assistantSendFailed => 'Your message wasn\'t sent. Try again.';

  @override
  String get assistantTooMany =>
      'You\'ve asked a lot this hour. Wait a little, or open a ticket.';

  @override
  String get assistantName => 'DEFYX';

  @override
  String get assistantHint => 'Do you need any help?';

  @override
  String get assistantAiNotice =>
      'We can\'t take responsibility for AI answers, and our team may read your chat. Don\'t send passwords or config links. We remove personal details, anonymize chats for training and delete them after 90 days.';

  @override
  String get assistantGetPremium => 'Get Premium';

  @override
  String get assistantNotSolvedPremium => 'Not solved, get Premium';

  @override
  String get assistantHeldFree =>
      'This needs a person from our team. With Premium, you can open a ticket and they\'ll answer you here.';

  @override
  String get assistantBusyFree =>
      'Lots of people are asking right now. Try again in a minute. Premium users\' questions are answered first.';

  @override
  String get assistantFailedFree =>
      'I couldn\'t answer right now. Try again later.';

  @override
  String get assistantTooManyFree =>
      'You\'ve asked a lot this hour. Wait a little.';

  @override
  String get assistantOffFree =>
      'The chat isn\'t available right now. Try again later. With Premium, you can write to us with the ticket form.';

  @override
  String get assistantTicketPremium => 'Tickets are for Premium users.';

  @override
  String get navVpn => 'VPN';

  @override
  String get stories => 'Stories';

  @override
  String get storyReadMore => 'Read more';

  @override
  String get storyHoldToPause => 'Hold to pause';

  @override
  String get storyLike => 'Like';

  @override
  String get storyMute => 'Don\'t show similar stories';

  @override
  String get storyMuteQuestion => 'Don\'t show similar stories?';

  @override
  String get storyMuteYes => 'Yes!';

  @override
  String get storyMuteCancel => 'Cancel';

  @override
  String storyMuteTopicQuestion(String topic) {
    return 'Would you like to stop receiving stories from the $topic topic?';
  }

  @override
  String get setupWizardTitle => 'Get Started';

  @override
  String get setupWizardIntro =>
      'For your first time using Defyx, these steps will guide you through the setup step by step.';

  @override
  String setupWizardStepLabel(int number) {
    return 'STEP $number';
  }

  @override
  String get setupWizardStepProfile => 'Create Profile';

  @override
  String get setupWizardStepFlowline => 'Fetch Flowline';

  @override
  String get setupWizardStepConfiguration => 'Configuration';

  @override
  String get notificationOpenLink => 'Open';

  @override
  String get insightsTitle => 'Insights';

  @override
  String get insightsHeadlineIs => 'is';

  @override
  String get insightsHeadlineTrust => 'yours to trust';

  @override
  String get insightsCheckConnected => 'Connected to VPN';

  @override
  String get insightsCheckLocation => 'Location is hidden';

  @override
  String get insightsCheckSameCountry => 'Same country as you';

  @override
  String get insightsCheckDnsActive => 'DNS is active';

  @override
  String get insightsCheckNoDnsLeaks => 'No DNS leaks';

  @override
  String get insightsCheckIpHidden => 'IP is hidden';

  @override
  String get insightsCheckPassed => 'passed';

  @override
  String get insightsCheckFailed => 'not protected';

  @override
  String get insightsCheckUnknown => 'not checked yet';

  @override
  String get insightsCheckMeasuring => 'still checking';

  @override
  String insightsActivityDays(int days) {
    return 'Last $days days activity';
  }

  @override
  String get insightsDataUse => 'Data use';

  @override
  String get insightsDataUseApps => 'Your apps';

  @override
  String get insightsDataUseOwn => 'Defyx itself';

  @override
  String insightsDataUseAtLeast(String amount) {
    return 'at least $amount';
  }

  @override
  String insightsDataUseInfo(int days) {
    return 'What your apps received and sent through Defyx in the last $days days. Defyx itself needs data too, to find a connection and keep it. It can\'t count all of that, so it says \"at least\".';
  }

  @override
  String get insightsLiveData => 'Live data usage';

  @override
  String insightsLiveDataInfo(int seconds) {
    return 'What your apps sent and received through Defyx in the last $seconds seconds. While you\'re connected, it updates every few seconds.';
  }

  @override
  String get insightsWeeklyUsage => 'Weekly usage';

  @override
  String insightsWeeklyUsageInfo(int days) {
    return 'What your apps sent and received through Defyx on each of the last $days days. Tap a day to see its total.';
  }

  @override
  String get insightsPremiumOnly => 'Premium only';

  @override
  String get insightsTopProtocols => 'Top protocols';

  @override
  String get insightsTopLocations => 'Top locations';

  @override
  String get insightsOther => 'Other';

  @override
  String insightsDuration(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String insightsMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String get insightsNoActivity =>
      'No activity yet. Connect and it shows up here.';

  @override
  String get insightsPrivacyNote =>
      'Kept on this device only, for 14 days. Never sent anywhere.';

  @override
  String get insightsClearHistory => 'Clear history';

  @override
  String get insightsClearConfirm =>
      'Delete the Defyx history on this device? You can\'t undo this.';

  @override
  String get insightsClearYes => 'Delete';

  @override
  String get insightsSecure => 'Your connection is secure';

  @override
  String get insightsNotSecure => 'Your connection isn\'t secure';

  @override
  String get insightsTapToConnect => 'Tap the lock to connect';

  @override
  String get insightsShieldTitle => 'Your shield';

  @override
  String get insightsShieldInfo =>
      'It turns green when you\'re connected and no check failed, and amber when you\'re not connected or a check failed. Tap a check to see what it means.';

  @override
  String get insightsCheckInfoConnected =>
      'Your traffic goes through Defyx\'s encrypted tunnel, so your network can\'t read or change it.';

  @override
  String get insightsCheckInfoDnsActive =>
      'Website names are looked up through the tunnel, not by your internet provider, so it can\'t see which sites you open.';

  @override
  String get insightsCheckInfoNoDnsLeaks =>
      'Makes sure no website lookup slips out past the tunnel to your internet provider. While you\'re connected, Defyx tests this with its own service; until the test has run, the check stays unticked.';

  @override
  String get insightsCheckInfoLocation =>
      'Websites see a different country than the one you\'re in.';

  @override
  String get insightsCheckInfoSameCountry =>
      'The VPN server is in your own country. Websites see its address, not yours, but they still see the same country. A server in another country hides that too.';

  @override
  String get insightsCheckInfoIpHidden =>
      'Websites see the VPN\'s address, not your own.';

  @override
  String insightsCheckNow(String state) {
    return 'Right now: $state';
  }

  @override
  String insightsActivityInfo(int days) {
    return 'How long Defyx protected you on each of the last $days days. Tap a bar to see that day.';
  }

  @override
  String get insightsTopProtocolsInfo =>
      'The connection methods that protected you the longest. Defyx picks the one that works best on your network.';

  @override
  String get insightsTopLocationsInfo =>
      'The countries your traffic left from, longest first.';

  @override
  String insightsAboutPart(String part) {
    return 'About $part';
  }

  @override
  String get insightsPremiumFreeNow => 'Premium feature, free for now';

  @override
  String get premiumFeatureInsights => 'CONNECTION INSIGHTS';

  @override
  String get premiumFeatureFreeNow => 'FREE FOR NOW';

  @override
  String get assistantPremiumOnly =>
      'Defyx Assistant is part of Premium: quick answers from our AI, and a support ticket to our team when you need a person.';

  @override
  String get assistantShareDetails => 'Share account & device info';

  @override
  String get assistantShareDetailsNote =>
      'When you ask the assistant, it sees your balance, orders, payments, tickets and device.';

  @override
  String get assistantHelpImprove => 'Help improve AI';

  @override
  String get assistantHelpImproveNote =>
      'Anonymized chats help us improve the assistant.';

  @override
  String get settingsAssistantSection => 'Assistant';

  @override
  String get assistantAiShortNotice => 'AI Answers can be wrong!';

  @override
  String get assistantMoreDetails => 'More details';

  @override
  String get assistantTicketTitle => 'Open a ticket?';

  @override
  String get assistantTicketBody =>
      'Our support team will read this chat and answer you here.';

  @override
  String get assistantTicketSettings =>
      'Your app settings go along, so we can help faster. Apps and sites you picked are only counted, not named.';

  @override
  String get assistantAttachLogs =>
      'Attach app logs (IPs, servers and keys are removed)';

  @override
  String get assistantTicketConfirm => 'Open ticket';

  @override
  String get premiumFeatureAiAssistant => 'PRIORITY AI SUPPORT';

  @override
  String get premiumFeatureSupportTickets => 'SUPPORT TICKETS';

  @override
  String get assistantTeaserExample => 'Example';

  @override
  String get assistantTeaserQuestion => 'My VPN connects but no sites open.';

  @override
  String get assistantTeaserAnswer =>
      'Try another connection method in Settings, then connect again. If it still doesn\'t work, our team can take a look.';

  @override
  String get insightsTitleConnectedPassed => 'You\'re connected to a VPN';

  @override
  String get insightsTitleConnectedFailed => 'You\'re not connected to a VPN';

  @override
  String get insightsTitleDnsActivePassed => 'DNS is enabled';

  @override
  String get insightsTitleDnsActiveFailed => 'DNS is disabled';

  @override
  String get insightsTitleNoDnsLeaksPassed => 'No DNS leaks';

  @override
  String get insightsTitleNoDnsLeaksFailed => 'Your DNS is leaking';

  @override
  String get insightsTitleLocationPassed => 'Your location is hidden';

  @override
  String get insightsTitleLocationFailed => 'Your location is exposed';

  @override
  String get insightsTitleIpHiddenPassed => 'Your IP is hidden';

  @override
  String get insightsTitleIpHiddenFailed => 'Your IP is exposed';

  @override
  String get confirm => 'Confirm';

  @override
  String assistantInLine(int position, num minutes) {
    final intl.NumberFormat minutesNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String minutesString = minutesNumberFormat.format(minutes);

    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'about $minutesString minutes',
      one: 'about a minute',
    );
    return 'Lots of questions right now. You\'re number $position in line, $_temp0 to go. You can close the chat: your answer will be here.';
  }

  @override
  String get assistantInLineFree =>
      'Premium users\' questions are answered first.';

  @override
  String get networkStatusCut =>
      'Internet abroad is cut right now. It\'s not your device.';

  @override
  String get networkStatusOffline =>
      'No internet. Check your Wi-Fi or mobile data.';

  @override
  String failedTryDeepScan(String deepScan) {
    return 'Weak internet? Turn on $deepScan in the settings and try again.';
  }

  @override
  String failedBuiltInOff(String reset) {
    return 'The built-in methods are off. Tap $reset in the settings to turn them on.';
  }

  @override
  String get configFeedbackQuestion => 'How was your connection quality?';

  @override
  String get configFeedbackLike => 'Like';

  @override
  String get configFeedbackDislike => 'Dislike';

  @override
  String get settingsQualityChecks => 'Automatic checks';

  @override
  String get settingsQualityChecksNote =>
      'Uses a little extra data to notice sooner when your connection gets slow or stops working, and offers the next config. At most a few MB a day. Pauses by itself on mobile data.';

  @override
  String get settingsConfigFeedback => 'Connection feedback';

  @override
  String get settingsConfigFeedbackNote =>
      'Asks how good your connection is, shortly after you connect.';

  @override
  String get slowConnectionOffer =>
      'This connection is slow. Try the next config for a faster one.';

  @override
  String get failingConnectionOffer =>
      'You\'re connected, but your apps get no answers. Try the next config.';

  @override
  String get deadConnectionOffer =>
      'This connection stopped working. Try the next config.';

  @override
  String get slowConnectionAgain =>
      'This connection is slow. Connecting again may help.';

  @override
  String get failingConnectionAgain =>
      'You\'re connected, but your apps get no answers. Connecting again may help.';

  @override
  String get deadConnectionAgain =>
      'This connection stopped working. Connect again.';

  @override
  String get slowConnectionNext => 'Next config';

  @override
  String get connectAgain => 'Connect again';

  @override
  String get slowConnectionNotNow => 'Not now';

  @override
  String vpnNoticeConnected(String method) {
    return 'Connected by $method';
  }

  @override
  String get vpnNoticeFailed => 'Connection failed';

  @override
  String get vpnNoticeNothingConnected =>
      'No config connected. Open Defyx to try again.';

  @override
  String get vpnNoticeAlerts => 'Connection problems';

  @override
  String get supportFormGreeting =>
      'Write everything in one message, press “Send”, then wait for the answer. You don\'t need to write again.';

  @override
  String get supportFormSteps => 'How it works';

  @override
  String get supportFormStepWrite => 'Write everything';

  @override
  String get supportFormStepSend => 'Press “Send”';

  @override
  String get supportFormStepWait => 'Wait for the answer';

  @override
  String get supportFormStepWaitSupport => 'Wait for support\'s answer';

  @override
  String get supportFormTopic => 'What is it about?';

  @override
  String get supportFormSkip => 'Skip';

  @override
  String get supportFormHints => 'Helpful to know:';

  @override
  String get supportFormHintWhat => 'What happened, and since when?';

  @override
  String get supportFormHintError => 'The exact error text, if there is one';

  @override
  String get supportFormHintTried => 'What have you already tried?';

  @override
  String get supportFormMessage => 'Write everything here…';

  @override
  String get supportFormNotSent =>
      'Not sent yet. Add anything missing, then press “Send”.';

  @override
  String get supportFormTooShort =>
      'Write a little more: what happened, and since when?';

  @override
  String get supportFormQuestionSent =>
      '✅ Your question is sent. The answer will come here, so you don\'t need to write again.';

  @override
  String get supportFormFollowUp =>
      'Is something missing? Write it in one message, then press “Send”.';

  @override
  String get supportFormNewQuestion => 'New question';

  @override
  String get supportFormForgot => 'I forgot something';

  @override
  String get supportFormForgotPrompt =>
      'What did you forget? Write it in one message, then press “Send”. You can do this once.';

  @override
  String supportFormWaiting(int id) {
    return 'Ticket #$id is with support. Please wait for the answer. It will come here, so you don\'t need to write again.';
  }

  @override
  String supportFormAnswered(int id) {
    return 'Support answered ticket #$id.';
  }

  @override
  String get supportFormReplyPrompt =>
      'Still need help? Write everything in one message, then press “Send” and wait for support\'s answer.';

  @override
  String get supportFormHeldBack =>
      'This wasn\'t sent. Your ticket is with support, please wait for the answer.';

  @override
  String get supportFormClosed =>
      'That ticket is closed. If you still need help, ask a new question.';

  @override
  String get supportFormTicketBody =>
      'Your question goes to our support team as you wrote it. Then wait for their answer here: you don\'t need to write again.';

  @override
  String get supportFormTicketSend => 'Send ticket';

  @override
  String get crashLogs => 'Crash Logs';

  @override
  String get crashLogsNote =>
      'Crashes from earlier runs, kept only on this device. Copy them to send to support.';

  @override
  String get crashLogsEmpty => 'No crashes recorded on this device.';

  @override
  String get crashLogsCopied => 'Crash logs copied to clipboard';

  @override
  String get crashLogCore => 'Core crash';

  @override
  String get crashLogTunnel => 'Tunnel crash';

  @override
  String get crashLogRecovered => 'Core error, app kept running';

  @override
  String get spokenDisconnecting => 'Disconnecting';

  @override
  String get spokenCoreDown => 'The VPN isn\'t working';

  @override
  String get spokenStopConnecting => 'Stop connecting';

  @override
  String spokenConfigStep(int step, int total) {
    return 'Config $step of $total';
  }

  @override
  String spokenConfigStepOnly(int step) {
    return 'Config $step';
  }

  @override
  String spokenConnectedFor(int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours and ',
      one: '1 hour and ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'Connected for $_temp0$_temp1';
  }

  @override
  String spokenLocation(String country) {
    return 'Location: $country';
  }

  @override
  String spokenPing(String ms) {
    return 'Ping: $ms milliseconds';
  }

  @override
  String get spokenPingMeasuring => 'Measuring the ping';

  @override
  String get spokenPingAgain => 'Measures it again';

  @override
  String get spokenStartSpeedTest => 'Start the speed test';

  @override
  String get spokenStopSpeedTest => 'Stops the speed test';

  @override
  String get spokenRefresh => 'Refresh';

  @override
  String get spokenAdd => 'Add';

  @override
  String spokenRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get spokenShowPassword => 'Show password';

  @override
  String get spokenHidePassword => 'Hide password';

  @override
  String get spokenNextStory => 'Next story';

  @override
  String get spokenPreviousStory => 'Previous story';

  @override
  String get spokenAd => 'Ad';

  @override
  String get spokenCopies => 'Copies it';

  @override
  String get spokenCopied => 'Copied';
}
