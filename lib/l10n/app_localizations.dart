import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
    Locale('ru'),
    Locale('zh'),
  ];

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'Defyx VPN'**
  String get appTitle;

  /// First part of the header brand title (large letter)
  ///
  /// In en, this message translates to:
  /// **'D'**
  String get headerTitleFirst;

  /// Remaining part of the header brand title (smaller text)
  ///
  /// In en, this message translates to:
  /// **'efyx'**
  String get headerTitleRest;

  /// Subtitle shown on splash screen
  ///
  /// In en, this message translates to:
  /// **'Crafted for secure internet access,\ndesigned for everyone, everywhere'**
  String get splashSubtitle;

  /// Connect button text
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// Disconnect button text
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// Connected status text
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// Disconnected status text
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// Connecting status text
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get connecting;

  /// Connecting status with group name
  ///
  /// In en, this message translates to:
  /// **'CONNECTING VIA {groupName}'**
  String connectingVia(String groupName);

  /// Status shown when switching connection method
  ///
  /// In en, this message translates to:
  /// **'SWITCHING METHOD'**
  String get switchingMethod;

  /// Speed test feature label
  ///
  /// In en, this message translates to:
  /// **'Speed Test'**
  String get speedTest;

  /// Download speed label
  ///
  /// In en, this message translates to:
  /// **'DOWNLOAD'**
  String get download;

  /// Upload speed label
  ///
  /// In en, this message translates to:
  /// **'UPLOAD'**
  String get upload;

  /// Ping label
  ///
  /// In en, this message translates to:
  /// **'PING'**
  String get ping;

  /// Latency label
  ///
  /// In en, this message translates to:
  /// **'LATENCY'**
  String get latency;

  /// Jitter label
  ///
  /// In en, this message translates to:
  /// **'JITTER'**
  String get jitter;

  /// Packet loss label
  ///
  /// In en, this message translates to:
  /// **'P.LOSS'**
  String get packetLoss;

  /// Instruction to tap to start speed test
  ///
  /// In en, this message translates to:
  /// **'TAP HERE'**
  String get tapHere;

  /// Settings menu label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Introduction menu item
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get introduction;

  /// Privacy policy menu item
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// Terms and conditions menu item
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// Our website menu item
  ///
  /// In en, this message translates to:
  /// **'Our Website'**
  String get ourWebsite;

  /// Marketplace menu item
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get marketplace;

  /// Quick menu item that opens the Defyx Assistant chat (on TV: the support ticket form on the market website)
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// Telegram bot menu item
  ///
  /// In en, this message translates to:
  /// **'Telegram Bot'**
  String get telegramBot;

  /// Source code link
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// Open source licenses link
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get openSourceLicenses;

  /// Beta community link
  ///
  /// In en, this message translates to:
  /// **'Beta Community'**
  String get betaCommunity;

  /// Close button text
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Copy logs button text
  ///
  /// In en, this message translates to:
  /// **'Copy Logs'**
  String get copyLogs;

  /// Message shown when logs are copied
  ///
  /// In en, this message translates to:
  /// **'Logs copied to clipboard'**
  String get logsCopied;

  /// Settings page row, and title of the log it opens
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get appLogs;

  /// App logs panel: shown when the log is empty, such as after clearing it
  ///
  /// In en, this message translates to:
  /// **'No logs yet.'**
  String get appLogsEmpty;

  /// Auto-refresh toggle label
  ///
  /// In en, this message translates to:
  /// **'Auto-refresh'**
  String get autoRefresh;

  /// Clear logs button text
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// Quick menu label
  ///
  /// In en, this message translates to:
  /// **'Quick Menu'**
  String get quickMenu;

  /// No internet connection status
  ///
  /// In en, this message translates to:
  /// **'No Internet'**
  String get noInternet;

  /// Error status
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// Loading status
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// Analyzing status
  ///
  /// In en, this message translates to:
  /// **'Analyzing'**
  String get analyzing;

  /// Megabits per second unit
  ///
  /// In en, this message translates to:
  /// **'Mbps'**
  String get mbps;

  /// Milliseconds unit
  ///
  /// In en, this message translates to:
  /// **'ms'**
  String get ms;

  /// Language setting label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Tips section header
  ///
  /// In en, this message translates to:
  /// **'TIPS'**
  String get tips;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Chinese language name
  ///
  /// In en, this message translates to:
  /// **'中文 (Chinese)'**
  String get chinese;

  /// Persian language name
  ///
  /// In en, this message translates to:
  /// **'Persian'**
  String get persian;

  /// Russian language name
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get russian;

  /// Got it button text
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// Learn more section title
  ///
  /// In en, this message translates to:
  /// **'LEARN MORE'**
  String get learnMore;

  /// Description of Defyx goal
  ///
  /// In en, this message translates to:
  /// **'The goal of Defyx is to ensure secure access to public information and provide a free browsing experience.'**
  String get defyxGoal;

  /// Status message - chilling state
  ///
  /// In en, this message translates to:
  /// **'is chilling.'**
  String get statusIsChilling;

  /// Headline line 1, shown right after the Defyx logo; line 2 finishes the sentence. Translate the two lines together so the whole sentence reads naturally, even if that moves words between them. Leave empty if your language needs nothing here (Persian and Russian do). Line 2 is one of: 'plugging in ...', 'powered up', 'doing science ...', 'testing speed ...', 'yours to shape'.
  ///
  /// In en, this message translates to:
  /// **'is'**
  String get statusIs;

  /// Status message - failed state
  ///
  /// In en, this message translates to:
  /// **'failed.'**
  String get statusFailed;

  /// Headline line 1, shown right after the Defyx logo; line 2 finishes the sentence. Translate the two lines together so the whole sentence reads naturally, even if that moves words between them. Leave empty if your language needs nothing here (Persian and Russian do). Line 2 is 'exited the matrix' (no internet).
  ///
  /// In en, this message translates to:
  /// **'has'**
  String get statusHas;

  /// Status message - returning state
  ///
  /// In en, this message translates to:
  /// **'is returning'**
  String get statusIsReturning;

  /// Status message - standby mode text
  ///
  /// In en, this message translates to:
  /// **'to standby mode.'**
  String get statusToStandbyMode;

  /// Status message - plugging in state
  ///
  /// In en, this message translates to:
  /// **'plugging in ...'**
  String get statusPluggingIn;

  /// Status message - powered up state
  ///
  /// In en, this message translates to:
  /// **'powered up'**
  String get statusPoweredUp;

  /// Status message - working state
  ///
  /// In en, this message translates to:
  /// **'doing science ...'**
  String get statusDoingScience;

  /// Status message - disconnected state
  ///
  /// In en, this message translates to:
  /// **'exited the matrix'**
  String get statusExitedMatrix;

  /// Status message - apology
  ///
  /// In en, this message translates to:
  /// **'we\'re sorry :('**
  String get statusSorry;

  /// Status message - connect prompt
  ///
  /// In en, this message translates to:
  /// **'Connect already'**
  String get statusConnectAlready;

  /// Status message - speed test in progress
  ///
  /// In en, this message translates to:
  /// **'testing speed ...'**
  String get statusTestingSpeed;

  /// Speed test headline line 1 after the Defyx logo; line 2 is 'to speed test'. Translate the two lines together.
  ///
  /// In en, this message translates to:
  /// **'is ready'**
  String get statusIsReady;

  /// Status connector word when DXcore handshake fails
  ///
  /// In en, this message translates to:
  /// **'is in trouble.'**
  String get statusIsInTrouble;

  /// Status message shown when DXcore cannot be verified
  ///
  /// In en, this message translates to:
  /// **'DXcore down.'**
  String get statusDXcoreDown;

  /// Speed test headline line 2, after 'Defyx is ready'. Translate the two lines together.
  ///
  /// In en, this message translates to:
  /// **'to speed test'**
  String get statusToSpeedTest;

  /// Settings status message
  ///
  /// In en, this message translates to:
  /// **'yours to shape'**
  String get statusYoursToShape;

  /// Settings section - connection method
  ///
  /// In en, this message translates to:
  /// **'CONNECTION METHOD'**
  String get settingsConnectionMethod;

  /// Settings section - escape mode
  ///
  /// In en, this message translates to:
  /// **'ESCAPE MODE'**
  String get settingsEscapeMode;

  /// Settings section - destination
  ///
  /// In en, this message translates to:
  /// **'DESTINATION'**
  String get settingsDestination;

  /// Settings section - split tunnel
  ///
  /// In en, this message translates to:
  /// **'SPLIT TUNNEL'**
  String get settingsSplitTunnel;

  /// Settings section - kill switch
  ///
  /// In en, this message translates to:
  /// **'KILL SWITCH'**
  String get settingsKillSwitch;

  /// Settings section - deep scan
  ///
  /// In en, this message translates to:
  /// **'DEEP SCAN'**
  String get settingsDeepScan;

  /// Settings label - included items
  ///
  /// In en, this message translates to:
  /// **'INCLUDED'**
  String get settingsIncluded;

  /// Split tunnel screen - title
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get splitTunnelPreferences;

  /// Split tunnel mode - disabled
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get splitTunnelModeOff;

  /// Split tunnel mode - exclude the selected items from the tunnel
  ///
  /// In en, this message translates to:
  /// **'EXCLUDE SELECTED'**
  String get splitTunnelModeExclude;

  /// Split tunnel mode - tunnel only the selected items
  ///
  /// In en, this message translates to:
  /// **'ONLY SELECTED'**
  String get splitTunnelModeOnly;

  /// Note under the split tunnel mode selector explaining when changes apply
  ///
  /// In en, this message translates to:
  /// **'changes to the split tunneling settings will take effect after connecting or reconnecting.'**
  String get splitTunnelReconnectNote;

  /// Split tunnel tab - addresses
  ///
  /// In en, this message translates to:
  /// **'ADDRESSES'**
  String get splitTunnelTabAddresses;

  /// Split tunnel tab - apps
  ///
  /// In en, this message translates to:
  /// **'APPS'**
  String get splitTunnelTabApps;

  /// Toast shown on the first Back press on the home screen
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// Split tunnel search field hint
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get splitTunnelSearch;

  /// Split tunnel options dropdown button
  ///
  /// In en, this message translates to:
  /// **'OPTIONS'**
  String get splitTunnelOptions;

  /// Split tunnel options menu - import split tunnel selection
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get splitTunnelImportApps;

  /// Split tunnel options menu - export split tunnel selection
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get splitTunnelExportApps;

  /// Toast shown after split tunnel selection is copied
  ///
  /// In en, this message translates to:
  /// **'Settings copied'**
  String get splitTunnelAppsCopied;

  /// Toast shown after split tunnel selection is imported
  ///
  /// In en, this message translates to:
  /// **'Settings imported'**
  String get splitTunnelAppsImported;

  /// Error shown when clipboard contains no split tunnel selection
  ///
  /// In en, this message translates to:
  /// **'No list on clipboard'**
  String get splitTunnelAppsClipboardEmpty;

  /// Error shown when clipboard read or write fails
  ///
  /// In en, this message translates to:
  /// **'Clipboard unavailable'**
  String get splitTunnelAppsClipboardFailed;

  /// Error shown when import text cannot be parsed
  ///
  /// In en, this message translates to:
  /// **'Can\'t import this list'**
  String get splitTunnelAppsParseFailed;

  /// Split tunnel address input hint
  ///
  /// In en, this message translates to:
  /// **'type here ...'**
  String get splitTunnelAddressHint;

  /// Error shown when a split tunnel domain rule is not a valid domain
  ///
  /// In en, this message translates to:
  /// **'enter a valid domain, e.g. example.com'**
  String get splitTunnelInvalidDomain;

  /// Error shown when a split tunnel geoip rule is not a country code, IP address or CIDR range
  ///
  /// In en, this message translates to:
  /// **'enter a country code, IP address or CIDR range, e.g. ir, 8.8.8.8 or 10.0.0.0/8'**
  String get splitTunnelInvalidGeoip;

  /// Split tunnel app path input hint
  ///
  /// In en, this message translates to:
  /// **'type or route it ...'**
  String get splitTunnelAppHint;

  /// Split tunnel menu - pick an executable file
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get splitTunnelBrowseFile;

  /// Split tunnel menu - pick a folder
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get splitTunnelBrowseFolder;

  /// Split tunnel apps tab - empty list message
  ///
  /// In en, this message translates to:
  /// **'No apps found'**
  String get splitTunnelNoApps;

  /// Split tunnel tab, always shown but enabled only in exclude mode - the list of countries; picking one makes its sites skip the VPN
  ///
  /// In en, this message translates to:
  /// **'COUNTRIES'**
  String get splitTunnelTabCountry;

  /// Split tunnel country tab - empty list message
  ///
  /// In en, this message translates to:
  /// **'No countries found'**
  String get splitTunnelGeoSitesEmpty;

  /// Split tunnel country tab - the list could not be fetched and none is saved
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the countries. Check your internet and try again.'**
  String get splitTunnelGeoSitesLoadFailed;

  /// Split tunnel country tab - button that fetches the list again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get splitTunnelGeoSitesRetry;

  /// Settings label - excluded items
  ///
  /// In en, this message translates to:
  /// **'EXCLUDED'**
  String get settingsExcluded;

  /// Settings error message - core requirement
  ///
  /// In en, this message translates to:
  /// **'At least one core must remain enabled'**
  String get settingsAtLeastOneCoreRequired;

  /// Settings button - reset to default
  ///
  /// In en, this message translates to:
  /// **'RESET'**
  String get settingsResetToDefault;

  /// Settings page: title of the last group, with the language, haptic feedback and the ways to Health checks, Privacy and Logs. In capitals like the titles above it
  ///
  /// In en, this message translates to:
  /// **'APP'**
  String get settingsAppGroup;

  /// Settings page row, and title of the panel it opens: the checks of the connection. Not a visit to the doctor
  ///
  /// In en, this message translates to:
  /// **'Health checks'**
  String get settingsHealthChecks;

  /// Settings page row, and title of the panel it opens: what the app shares
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// Language menu: follow the language of the device
  ///
  /// In en, this message translates to:
  /// **'Auto Detect'**
  String get settingsAutoDetect;

  /// Settings page: haptic feedback switch
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get settingsHapticFeedback;

  /// Offline flowline notification message
  ///
  /// In en, this message translates to:
  /// **'Flowline updates have been paused because the offline version is currently being used.'**
  String get offlineFlowlineMessage;

  /// Offline flowline undo button
  ///
  /// In en, this message translates to:
  /// **'UNDO'**
  String get offlineFlowlineUndo;

  /// Update dialog title - optional update
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailable;

  /// Update dialog title - mandatory update
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequired;

  /// Update dialog message - optional update
  ///
  /// In en, this message translates to:
  /// **'To get the most out of the app and enjoy the latest improvements, please update to the newest version.'**
  String get updateOptionalMessage;

  /// Update dialog message - mandatory update
  ///
  /// In en, this message translates to:
  /// **'To continue using Defyx, please update to the latest version. This update includes critical improvements and is required for app functionality.'**
  String get updateRequiredMessage;

  /// Update dialog: how much the update downloads, in megabytes
  ///
  /// In en, this message translates to:
  /// **'Download size: {size} MB'**
  String updateDownloadSize(String size);

  /// Toast when the app starts downloading an optional update itself
  ///
  /// In en, this message translates to:
  /// **'Downloading the update. We\'ll let you know when it\'s ready.'**
  String get updateDownloading;

  /// Update button label while the app downloads the update
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String updateDownloadProgress(int percent);

  /// Toast after an in-app update finished downloading in the background
  ///
  /// In en, this message translates to:
  /// **'Update downloaded. Restart Defyx to install it.'**
  String get updateReadyToInstall;

  /// Toast action that restarts the app to install a downloaded update
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get updateRestart;

  /// Update dialog button - update action
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// Update dialog button - dismiss action
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// Sync menu - update methods option
  ///
  /// In en, this message translates to:
  /// **'Update Methods'**
  String get updateMethods;

  /// Sync menu - import configuration file option
  ///
  /// In en, this message translates to:
  /// **'Import Config'**
  String get importConfig;

  /// Toast after importing a config file: its configs are listed under the connection methods
  ///
  /// In en, this message translates to:
  /// **'Your config is in the list now.'**
  String get configImportDone;

  /// Toast after importing a config file that holds no config, or only expired ones
  ///
  /// In en, this message translates to:
  /// **'This file has no active config, only the built-in methods.'**
  String get configImportEmpty;

  /// Toast when an imported config file is damaged or is not a Defyx file
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be opened. Download it again and retry.'**
  String get configImportFailed;

  /// Under the connection methods, while some of them come from an imported file
  ///
  /// In en, this message translates to:
  /// **'You imported configs from a file. When you use them, their owner sees this device in their list.'**
  String get importedConfigsNotice;

  /// Button next to importedConfigsNotice: removes the imported configs
  ///
  /// In en, this message translates to:
  /// **'REMOVE'**
  String get importedConfigsRemove;

  /// Toast after connecting with an imported config whose plan is on as many devices as it allows
  ///
  /// In en, this message translates to:
  /// **'This plan is already used on as many devices as it allows, so its configs were removed from your list.'**
  String get importedConfigsDeviceLimit;

  /// Toast after connecting with an imported config whose owner removed this device from their device list
  ///
  /// In en, this message translates to:
  /// **'The owner of these configs removed your device, so they were removed from your list.'**
  String get importedConfigsDeviceRemoved;

  /// Asks before the imported configs are removed
  ///
  /// In en, this message translates to:
  /// **'Remove the imported configs? To use them again, you need the file.'**
  String get importedConfigsRemoveQuestion;

  /// Sync menu label
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get synchronization;

  /// Donation widget title
  ///
  /// In en, this message translates to:
  /// **'Donation'**
  String get settingsDonation;

  /// Donation widget description text
  ///
  /// In en, this message translates to:
  /// **'Help us break down the walls of digital censorship and internet filtering.'**
  String get settingsDonationDescription;

  /// Training center widget title
  ///
  /// In en, this message translates to:
  /// **'Training center'**
  String get settingsTrainingCenter;

  /// Training center widget description text
  ///
  /// In en, this message translates to:
  /// **'Learn how to use DefyxVPN through our YouTube tutorials.'**
  String get settingsTrainingCenterDescription;

  /// Premium login dialog title
  ///
  /// In en, this message translates to:
  /// **'Authentication Required'**
  String get authenticationRequired;

  /// Premium login dialog description
  ///
  /// In en, this message translates to:
  /// **'To access your Premium subscription(s), you need to login or create an account through the Defyx website.'**
  String get premiumLoginDescription;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Email field hint text
  ///
  /// In en, this message translates to:
  /// **'example@domain.com'**
  String get emailHint;

  /// Email validation error message
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get emailValidation;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Password field hint text
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// Password validation error message
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordValidation;

  /// Password minimum length validation error
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// Sign up prompt text
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccount;

  /// Sign up link text
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// Login failed toast message
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please check your credentials and try again.'**
  String get loginFailed;

  /// Toast when a login could not reach the server at all. 'Connect' is what the app's main button does: some networks block the server, and through the VPN it can be reached
  ///
  /// In en, this message translates to:
  /// **'Our server can\'t be reached. Check your internet, or connect first and then log in.'**
  String get loginServerUnreachable;

  /// Login success toast message
  ///
  /// In en, this message translates to:
  /// **'Login successful!'**
  String get loginSuccess;

  /// Code field label
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// Code field hint text
  ///
  /// In en, this message translates to:
  /// **'Enter your access code'**
  String get codeHint;

  /// Code validation error message
  ///
  /// In en, this message translates to:
  /// **'Please enter your code'**
  String get codeValidation;

  /// Premium login by code dialog description
  ///
  /// In en, this message translates to:
  /// **'To access your Premium subscription(s), enter the access code provided to you.'**
  String get premiumLoginByCodeDescription;

  /// Premium trouble dialog title
  ///
  /// In en, this message translates to:
  /// **'Having trouble?'**
  String get havingTrouble;

  /// Premium trouble dialog - text placed directly before the email address, which is followed by a period
  ///
  /// In en, this message translates to:
  /// **'You are currently signed in with the email address'**
  String get signedInAs;

  /// Premium account tab - shown instead of the email address when signed in with a guest account (created automatically when buying without signing in). {account} is guestAccount, in bold
  ///
  /// In en, this message translates to:
  /// **'You are currently signed in with a {account}.'**
  String signedInAsGuest(String account);

  /// The words for {account} in signedInAsGuest, in the form that sentence needs; shown in bold
  ///
  /// In en, this message translates to:
  /// **'guest account'**
  String get guestAccount;

  /// Premium trouble dialog - import instructions
  ///
  /// In en, this message translates to:
  /// **'If your Premium subscriptions cannot be loaded due to internet restrictions and you\'re unable to connect using the available methods, you can import the file obtained from the Marketplace into the app.'**
  String get premiumImportDescription;

  /// Account page, on an active plan: the date it ends, such as Mar 3, 2027
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String accountPlanValidUntil(String date);

  /// Account page, on an active plan: how many countries it connects through
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 location} other{{count} locations}}'**
  String accountPlanLocations(int count);

  /// Account page, when the signed-in account has no plan that works now
  ///
  /// In en, this message translates to:
  /// **'No active plan found.'**
  String get accountNoActivePlan;

  /// Account page, after accountNoActivePlan: a link to the Plans tab
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get accountSeePlans;

  /// Premium trouble dialog - sign out prompt
  ///
  /// In en, this message translates to:
  /// **'Planning to exit?'**
  String get planningToExit;

  /// Sign out link text
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// Sign out success toast message
  ///
  /// In en, this message translates to:
  /// **'Signed out successfully!'**
  String get signOutSuccess;

  /// Cancel action
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Permanent account deletion action
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// Permanent account deletion confirmation
  ///
  /// In en, this message translates to:
  /// **'Your account will be permanently deleted, along with any active Premium plan and your wallet balance. This can\'t be undone, and we can\'t restore it.'**
  String get deleteAccountConfirmation;

  /// Account deletion success message
  ///
  /// In en, this message translates to:
  /// **'Account deleted successfully.'**
  String get deleteAccountSuccess;

  /// Account deletion failure message
  ///
  /// In en, this message translates to:
  /// **'Account deletion failed'**
  String get deleteAccountFailed;

  /// Title of the dialog that confirms permanent account deletion
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// Asks the user to type the confirmation word before the account can be deleted
  ///
  /// In en, this message translates to:
  /// **'To confirm, type {word} below.'**
  String deleteAccountTypeToConfirm(String word);

  /// The word the user must type to confirm account deletion; keep it short and easy to type on this language's keyboard
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get deleteAccountConfirmWord;

  /// Title of the dialog that confirms signing out
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// Explains what signing out means before the user confirms
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to sign in again to use your Premium connection methods on this device.'**
  String get signOutConfirmation;

  /// Premium widget - marketplace title
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get settingsMarketplace;

  /// Premium widget - marketplace description
  ///
  /// In en, this message translates to:
  /// **'Get premium VPN access with\nfast and reliable connections.'**
  String get marketplaceDescription;

  /// Premium widget - logged in status
  ///
  /// In en, this message translates to:
  /// **'LOGGED IN'**
  String get loggedIn;

  /// Premium widget - login/register prompt
  ///
  /// In en, this message translates to:
  /// **'LOGIN OR REGISTER'**
  String get loginOrRegister;

  /// Premium widget - in place of loginOrRegister while Premium methods from an imported file are in the list
  ///
  /// In en, this message translates to:
  /// **'PREMIUM ACTIVE'**
  String get premiumActive;

  /// Above the login, for somebody who is signed out and has Premium from an imported file
  ///
  /// In en, this message translates to:
  /// **'You\'re using Premium from a file. Sign in only if it\'s your own account.'**
  String get premiumFromFileNote;

  /// Login by code button text
  ///
  /// In en, this message translates to:
  /// **'Login by code'**
  String get loginByCode;

  /// Back to email login button text
  ///
  /// In en, this message translates to:
  /// **'Back to login by email'**
  String get backToLoginByEmail;

  /// Connection required dialog title
  ///
  /// In en, this message translates to:
  /// **'Connection Required'**
  String get connectionRequired;

  /// Connection required dialog description
  ///
  /// In en, this message translates to:
  /// **'To complete a secure login or registration process, you must first establish a connection using one of the available connection methods.'**
  String get connectionRequiredDescription;

  /// Speed test error message - generic failure
  ///
  /// In en, this message translates to:
  /// **'Speed test failed. Please try again.'**
  String get speedTestFailed;

  /// Speed test message shown after a completed test when the connection was too slow or unstable
  ///
  /// In en, this message translates to:
  /// **'Your connection seems slow or unstable.'**
  String get speedTestConnectionUnstable;

  /// Speed test: the most data one test uses, shown under the headline before and during a test
  ///
  /// In en, this message translates to:
  /// **'Uses up to about {megabytes} MB'**
  String speedTestMayUse(int megabytes);

  /// Speed test: the data the finished test used, shown under the headline after it
  ///
  /// In en, this message translates to:
  /// **'This test used about {megabytes} MB'**
  String speedTestUsed(int megabytes);

  /// TV remote hint under the connection method list: hold the remote's OK button on a method to start moving it
  ///
  /// In en, this message translates to:
  /// **'Hold OK to reorder'**
  String get tvHoldOkToReorder;

  /// TV remote hint while a connection method is being moved: Up/Down move it, OK ends moving
  ///
  /// In en, this message translates to:
  /// **'▲ ▼ to move · OK to finish'**
  String get tvMoveModeHint;

  /// Title of the one-time invitation to our Telegram channel, shown after connecting
  ///
  /// In en, this message translates to:
  /// **'Join our Telegram channel'**
  String get channelInviteTitle;

  /// Body of the Telegram channel invitation. The channel is in Persian for Persian users and in English for everyone else.
  ///
  /// In en, this message translates to:
  /// **'We post new versions, updates on internet disruptions and tips there. It\'s the official Defyx channel, so you always know where to get the original app.'**
  String get channelInviteMessage;

  /// Button of the Telegram channel invitation that opens the channel
  ///
  /// In en, this message translates to:
  /// **'Open the channel'**
  String get channelInviteOpen;

  /// Button that closes the Telegram channel invitation
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get channelInviteDismiss;

  /// Title of the notice shown after connecting on Android when Private DNS is set to a hostname
  ///
  /// In en, this message translates to:
  /// **'Private DNS is on'**
  String get privateDnsTitle;

  /// Body of the Private DNS notice. Use the names Android shows for the Private DNS options in this language.
  ///
  /// In en, this message translates to:
  /// **'Your phone sends its DNS lookups to {host}. If websites do not open while you are connected, set Private DNS to Automatic or Off in your network settings.'**
  String privateDnsMessage(String host);

  /// Button of the Private DNS notice that opens the Android network settings
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get privateDnsOpenSettings;

  /// Button that closes the Private DNS notice
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get privateDnsDismiss;

  /// Title of the notice in a copy of the app that is not signed by us
  ///
  /// In en, this message translates to:
  /// **'This isn\'t the original Defyx'**
  String get unofficialCopyTitle;

  /// Body of the notice in a copy of the app that is not signed by us, shown after connecting every few days. The ways to get the original follow.
  ///
  /// In en, this message translates to:
  /// **'We didn\'t make this copy, so we can\'t tell what was changed in it or whether it\'s safe. The original is free.'**
  String get unofficialCopyMessage;

  /// Body of the notice in a copy of the app that we stopped from connecting because it proved harmful. The ways to get the original follow.
  ///
  /// In en, this message translates to:
  /// **'This copy isn\'t safe, so we stopped it from connecting. The original is free.'**
  String get unofficialCopyBlocked;

  /// Start of the line that explains how to get the original from GitHub; unofficialCopyGithubSteps follows on the same line
  ///
  /// In en, this message translates to:
  /// **'From GitHub:'**
  String get unofficialCopyFromGithub;

  /// The steps after unofficialCopyFromGithub. The order matters: Android can't install the original over the copy, and without the copy there is no VPN to download with.
  ///
  /// In en, this message translates to:
  /// **'download the file now, delete this copy, then open the file.'**
  String get unofficialCopyGithubSteps;

  /// Start of the line that explains how to get the original from Google Play; unofficialCopyPlaySteps follows on the same line
  ///
  /// In en, this message translates to:
  /// **'From Google Play:'**
  String get unofficialCopyFromPlay;

  /// The steps after unofficialCopyFromPlay. Google Play can't install the original over the copy.
  ///
  /// In en, this message translates to:
  /// **'delete this copy first, then install Defyx.'**
  String get unofficialCopyPlaySteps;

  /// Button of the unofficial copy notice that downloads the original app's file from GitHub
  ///
  /// In en, this message translates to:
  /// **'Download from GitHub'**
  String get unofficialCopyDownload;

  /// Button of the unofficial copy notice that opens the app's page on Google Play
  ///
  /// In en, this message translates to:
  /// **'Open Google Play'**
  String get unofficialCopyOpenPlay;

  /// Button that closes the unofficial copy notice until the next time
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get unofficialCopyLater;

  /// Button that closes the notice in a copy of the app that can't connect
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get unofficialCopyDismiss;

  /// Text under the subscription name in the marketplace info sheet
  ///
  /// In en, this message translates to:
  /// **'This premium subscription was purchased directly from Defyx.'**
  String get marketplaceInfoDescription;

  /// Label inside the data usage ring of the marketplace info sheet
  ///
  /// In en, this message translates to:
  /// **'Remaining data'**
  String get marketplaceInfoRemainingData;

  /// Label inside the time usage ring of the marketplace info sheet
  ///
  /// In en, this message translates to:
  /// **'Remaining time'**
  String get marketplaceInfoRemainingTime;

  /// Gigabytes unit shown after the total data volume
  ///
  /// In en, this message translates to:
  /// **'GB'**
  String get marketplaceInfoGigabytes;

  /// Megabytes unit shown after the total data volume when it is below 1 GB
  ///
  /// In en, this message translates to:
  /// **'MB'**
  String get marketplaceInfoMegabytes;

  /// Days unit shown after the total subscription days
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get marketplaceInfoDays;

  /// Warning shown in the marketplace info sheet when the usage request fails
  ///
  /// In en, this message translates to:
  /// **'Could not load your usage. Check your connection and try again.'**
  String get marketplaceInfoUsageError;

  /// Button that reloads the usage in the marketplace info sheet
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get marketplaceInfoRetry;

  /// Text of the jump card in the marketplace info sheet
  ///
  /// In en, this message translates to:
  /// **'Switch server without changing location.'**
  String get marketplaceInfoJumpDescription;

  /// Jump card in the marketplace info sheet, and toast after a tap on it, when a jump would find no other server: the button is off. 'Method' is one of the connection methods in the settings.
  ///
  /// In en, this message translates to:
  /// **'There\'s no other server in this country right now. Try another country or method.'**
  String get marketplaceInfoJumpNoServer;

  /// Button that moves the subscription to another server in the same location
  ///
  /// In en, this message translates to:
  /// **'Jump'**
  String get marketplaceInfoJump;

  /// Toast shown after the subscription moved to another server
  ///
  /// In en, this message translates to:
  /// **'Server switched successfully.'**
  String get marketplaceInfoJumpSuccess;

  /// Toast shown when moving the subscription to another server fails. The reason is appended after a colon.
  ///
  /// In en, this message translates to:
  /// **'Could not switch server'**
  String get marketplaceInfoJumpFailed;

  /// Title of the warning shown before switching server while the VPN is running
  ///
  /// In en, this message translates to:
  /// **'VPN will be disconnected'**
  String get jumpDisconnectTitle;

  /// Body of the warning shown before switching server while the VPN is running
  ///
  /// In en, this message translates to:
  /// **'Switching server disconnects your VPN. Do you want to continue?'**
  String get jumpDisconnectMessage;

  /// Button that confirms disconnecting the VPN and switching server
  ///
  /// In en, this message translates to:
  /// **'Yes, switch server'**
  String get jumpDisconnectConfirm;

  /// Title of the privacy notice shown on first launch
  ///
  /// In en, this message translates to:
  /// **'Privacy Notice'**
  String get privacyNoticeTitle;

  /// First line of the privacy notice, followed by a list
  ///
  /// In en, this message translates to:
  /// **'What DefyxVPN sends, and where:'**
  String get privacyNoticeIntro;

  /// Privacy notice item about the app's own requests. Shown as a list item; the app draws the bullet, so do not add one.
  ///
  /// In en, this message translates to:
  /// **'When the app starts and when you connect, it fetches connection settings and looks up your internet provider from your IP address, using DefyxVPN\'s servers and IP lookup services such as freeipapi.com and ip.sb. Your account details are sent when you sign in to Premium.'**
  String get privacyNoticeConnection;

  /// Privacy notice item about Firebase: on by default, turned off in Settings. Shown outside the EU, EEA, UK and Switzerland. Shown as a list item; the app draws the bullet, so do not add one.
  ///
  /// In en, this message translates to:
  /// **'Usage statistics and crash reports go to Google Firebase. They include your internet provider\'s name, the connection method and the country of the VPN exit. To stop this, turn off Share Diagnostics in Settings › Privacy. On Windows and Linux, DefyxVPN forwards crash diagnostics to Cloud Firestore.'**
  String get privacyNoticeTelemetry;

  /// Privacy notice item about Firebase, shown in the EU, EEA, UK and Switzerland, where the notice asks with a checkbox below it. Shown as a list item; the app draws the bullet, so do not add one.
  ///
  /// In en, this message translates to:
  /// **'Only if you allow it below: usage statistics and crash reports go to Google Firebase. They include your internet provider\'s name, the connection method and the country of the VPN exit. On Windows and Linux, DefyxVPN forwards crash diagnostics to Cloud Firestore.'**
  String get privacyNoticeTelemetryOptIn;

  /// Label of the consent checkbox in the privacy notice (EU, EEA, UK and Switzerland only)
  ///
  /// In en, this message translates to:
  /// **'Share usage statistics and crash reports'**
  String get privacyNoticeShareDiagnostics;

  /// Privacy notice hint under the consent checkbox. Use the names shown for Settings and for the Privacy row in this language.
  ///
  /// In en, this message translates to:
  /// **'You can change this at any time in Settings › Privacy.'**
  String get privacyNoticeChangeLater;

  /// Privacy notice item about AdMob. Shown as a list item; the app draws the bullet, so do not add one.
  ///
  /// In en, this message translates to:
  /// **'Ads come from Google AdMob, which may ask for your consent to personalize them.'**
  String get privacyNoticeAds;

  /// Privacy notice item about the speed test. Shown as a list item; the app draws the bullet, so do not add one.
  ///
  /// In en, this message translates to:
  /// **'Speed test results go to Cloudflare when you run a test.'**
  String get privacyNoticeSpeedTest;

  /// Privacy notice item about the anonymous daily user count, sent whatever the user chooses below. Shown as a list item; the app draws the bullet, so do not add one.
  ///
  /// In en, this message translates to:
  /// **'Once a day while you\'re connected, the app sends DefyxVPN\'s servers an anonymous count: the platform and whether it\'s a TV, the app version, where you got the app, on Android the key it was signed with, and whether you share usage statistics. No identifier, account or IP address is kept; it only tells us how many people use DefyxVPN and which copies of the app are ours. A copy that isn\'t ours also sends its app name and package name.'**
  String get privacyNoticeUsageCount;

  /// Privacy notice item: the app's own traffic also goes through the VPN. Shown as a list item; the app draws the bullet, so do not add one.
  ///
  /// In en, this message translates to:
  /// **'While the VPN is connected, the app sends its own connections through it as well, apart from those that set up the VPN.'**
  String get privacyNoticeOwnTraffic;

  /// Privacy notice paragraph about local storage
  ///
  /// In en, this message translates to:
  /// **'Your internet provider\'s name is also kept on this device to speed up later connections.'**
  String get privacyNoticeLocal;

  /// Privacy notice line on Android and iOS
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to install the VPN profile.'**
  String get privacyNoticeVpnProfile;

  /// Button that closes the privacy notice
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get privacyNoticeGotIt;

  /// Privacy: switch for sending usage statistics and crash reports
  ///
  /// In en, this message translates to:
  /// **'Share Diagnostics'**
  String get settingsShareDiagnostics;

  /// Privacy: under the Share Diagnostics switch, what is sent
  ///
  /// In en, this message translates to:
  /// **'Usage statistics and crash reports, with your internet provider\'s name, the connection method and the exit country.'**
  String get settingsShareDiagnosticsNote;

  /// Call to action on our own (in-house) ad banner, shown above a bouncing down arrow on phones; also under a tip in the tip box that opens a link
  ///
  /// In en, this message translates to:
  /// **'Tap to learn more'**
  String get adTapToLearnMore;

  /// Call to action on our own (in-house) ad banner, shown above a bouncing down arrow on desktop; also under a tip in the tip box that opens a link
  ///
  /// In en, this message translates to:
  /// **'Click to learn more'**
  String get adClickToLearnMore;

  /// Premium screen title
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTitle;

  /// Premium tab - account
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get premiumTabAccount;

  /// Premium tab - plans
  ///
  /// In en, this message translates to:
  /// **'PLANS'**
  String get premiumTabPlans;

  /// Premium tab - wallet
  ///
  /// In en, this message translates to:
  /// **'WALLET'**
  String get premiumTabWallet;

  /// Premium tab - support
  ///
  /// In en, this message translates to:
  /// **'SUPPORT'**
  String get premiumTabSupport;

  /// Plans screen - prompt to pick a plan duration
  ///
  /// In en, this message translates to:
  /// **'Select the plan duration you\'d like to purchase:'**
  String get selectPlanDuration;

  /// Plans screen - shown instead of the plans when they couldn't be loaded
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the plans. Check your internet and try again.'**
  String get premiumPlansLoadFailed;

  /// Plans screen - the button that loads the plans again after they couldn't be loaded
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get premiumPlansRetry;

  /// Price label shown next to a plan or top-up amount
  ///
  /// In en, this message translates to:
  /// **'{price} Credits'**
  String creditsPrice(String price);

  /// Price of a plan sold per device before a device count is picked: from its fewest devices to its most
  ///
  /// In en, this message translates to:
  /// **'{min} – {max} Credits'**
  String creditsPriceRange(String min, String max);

  /// Over the device counts on a plan's page; more devices come with more data
  ///
  /// In en, this message translates to:
  /// **'How many devices?'**
  String get premiumChooseDevices;

  /// A device count to buy a plan for
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 device} other{{count} devices}}'**
  String premiumDeviceCount(int count);

  /// The data a device count comes with
  ///
  /// In en, this message translates to:
  /// **'{gb} GB'**
  String premiumDataVolume(String gb);

  /// A device count that comes with unlimited data
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get premiumUnlimitedData;

  /// Screen-reader label of a device count: the count, then its data
  ///
  /// In en, this message translates to:
  /// **'{devices}, {volume}'**
  String premiumDeviceOption(String devices, String volume);

  /// Button that confirms the selected plan
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choose;

  /// Button that starts plan payment
  ///
  /// In en, this message translates to:
  /// **'Pay Now'**
  String get payNow;

  /// Plan details section title
  ///
  /// In en, this message translates to:
  /// **'What You\'ll Get'**
  String get whatYoullGet;

  /// Unit label for plan duration in months
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get months;

  /// Toast shown after a successful plan subscription
  ///
  /// In en, this message translates to:
  /// **'Successfully subscribed to the plan!'**
  String get subscriptionSuccess;

  /// Wallet top-up screen prompt
  ///
  /// In en, this message translates to:
  /// **'Please select the wallet top-up amount:'**
  String get selectTopUpAmount;

  /// Title of the payment success dialog
  ///
  /// In en, this message translates to:
  /// **'Payment Successful'**
  String get paymentSuccessful;

  /// Message in the payment success dialog
  ///
  /// In en, this message translates to:
  /// **'Your wallet has been topped up'**
  String get walletToppedUp;

  /// Continue button in the payment success dialog
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// Button that starts a wallet top-up purchase
  ///
  /// In en, this message translates to:
  /// **'Purchase credits'**
  String get purchaseCredits;

  /// Back button label
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Snackbar shown when no top-up amount is selected
  ///
  /// In en, this message translates to:
  /// **'Please select an amount'**
  String get selectAmount;

  /// Wallet balance label
  ///
  /// In en, this message translates to:
  /// **'BALANCE'**
  String get balance;

  /// Button that opens the wallet top-up form
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get topUp;

  /// Dialog shown when a guest tries to use premium features
  ///
  /// In en, this message translates to:
  /// **'You need to register to access premium features.'**
  String get registerToAccessPremium;

  /// Sign in / register with Apple button
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// Button that opens the premium login section
  ///
  /// In en, this message translates to:
  /// **'Go to login section'**
  String get goToLoginSection;

  /// Button that opens login by code
  ///
  /// In en, this message translates to:
  /// **'Easy Login'**
  String get easyLogin;

  /// Support screen title
  ///
  /// In en, this message translates to:
  /// **'Need Help?'**
  String get needHelp;

  /// Support screen description
  ///
  /// In en, this message translates to:
  /// **'Contact our support team through the following channels:'**
  String get supportContactDescription;

  /// Telegram support channel label
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get telegram;

  /// Website support channel label
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// Connection methods section: subscriptions bought from Defyx
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get settingsMethodsPremium;

  /// Connection methods section: configs bought from other sellers in the marketplace
  ///
  /// In en, this message translates to:
  /// **'MARKET'**
  String get settingsMethodsMarket;

  /// Connection methods section: the methods every user has
  ///
  /// In en, this message translates to:
  /// **'BUILT-IN'**
  String get settingsMethodsBuiltIn;

  /// Connection methods section: free methods with limited time and data (invites, free trial, queue, gifts)
  ///
  /// In en, this message translates to:
  /// **'REWARDS'**
  String get settingsMethodsRewards;

  /// Connection methods section header: how many of its methods are switched on, e.g. 2 of 3
  ///
  /// In en, this message translates to:
  /// **'{active} of {total}'**
  String settingsMethodsOnCount(int active, int total);

  /// Under a market config: who sells it
  ///
  /// In en, this message translates to:
  /// **'by {seller}'**
  String settingsMethodsBySeller(String seller);

  /// Under a paid plan or reward: days until it ends
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left} other{{days} days left}}'**
  String settingsMethodsDaysLeft(int days);

  /// Under a plan or reward that has ended
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get settingsMethodsExpired;

  /// Under a plan: the row for the plan's own config (its subscription), next to its locations and SOS backup
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get settingsMethodsSubscription;

  /// Small note above the built-in methods: the user never sorted this list, so the app put the one that connects best on top
  ///
  /// In en, this message translates to:
  /// **'Sorted by best connection'**
  String get settingsMethodsBestFirst;

  /// Small note above a plan's countries: the user never sorted this list, so the app has the fastest country on top
  ///
  /// In en, this message translates to:
  /// **'Sorted by speed'**
  String get settingsMethodsFastestFirst;

  /// Premium tab - first line of the headline, in large green letters, above premiumLandingSubheadline
  ///
  /// In en, this message translates to:
  /// **'UNLOCK'**
  String get premiumLandingHeadline;

  /// Premium tab - second line of the headline, under premiumLandingHeadline
  ///
  /// In en, this message translates to:
  /// **'More Possibilities'**
  String get premiumLandingSubheadline;

  /// Premium tab - text under the headline
  ///
  /// In en, this message translates to:
  /// **'Get exclusive access to dedicated servers, preferred locations, an ad-free experience, priority answers from our AI assistant, and support from our team'**
  String get premiumLandingDescription;

  /// Premium tab - text under the headline, in builds without the AI assistant
  ///
  /// In en, this message translates to:
  /// **'Get exclusive access to dedicated servers, preferred locations, an ad-free experience, and support from our team'**
  String get premiumLandingDescriptionNoAssistant;

  /// Premium tab - feature badge
  ///
  /// In en, this message translates to:
  /// **'DEDICATED SERVERS'**
  String get premiumFeatureDedicatedServers;

  /// Premium tab - feature badge
  ///
  /// In en, this message translates to:
  /// **'AD-FREE'**
  String get premiumFeatureAdFree;

  /// Premium tab - feature badge
  ///
  /// In en, this message translates to:
  /// **'CHOOSE YOUR LOCATION'**
  String get premiumFeatureChooseLocation;

  /// Premium tab - feature badge
  ///
  /// In en, this message translates to:
  /// **'HIGHER SPEEDS'**
  String get premiumFeatureHigherSpeeds;

  /// Premium tab - feature badge: a connection stops working less often
  ///
  /// In en, this message translates to:
  /// **'FEWER DROPS'**
  String get premiumFeatureFewerDrops;

  /// Premium tab - feature badge: one plan works on several devices at the same time
  ///
  /// In en, this message translates to:
  /// **'SEVERAL DEVICES AT ONCE'**
  String get premiumFeatureSeveralDevices;

  /// Premium tab - button shown when signed out; opens the Premium sign-in
  ///
  /// In en, this message translates to:
  /// **'UNLOCK ACCESS'**
  String get premiumUnlockAccess;

  /// Premium tab - button shown when signed in; opens the Premium plans
  ///
  /// In en, this message translates to:
  /// **'LET\'S EXPLORE'**
  String get premiumLetsExplore;

  /// Premium tab - button shown to users who have Premium; opens their account
  ///
  /// In en, this message translates to:
  /// **'USER AREA'**
  String get premiumUserArea;

  /// Premium tab - first line of the headline for users who have Premium, in place of premiumLandingHeadline
  ///
  /// In en, this message translates to:
  /// **'UNLOCKED'**
  String get premiumLandingHeadlineActive;

  /// Premium tab - text under the headline for users who have Premium
  ///
  /// In en, this message translates to:
  /// **'Your Premium subscription is active. Enjoy dedicated servers, preferred locations, an ad-free experience, and support from our AI assistant and team'**
  String get premiumLandingDescriptionActive;

  /// Premium tab - text under the headline for users who have Premium, in builds without the AI assistant
  ///
  /// In en, this message translates to:
  /// **'Your Premium subscription is active. Enjoy dedicated servers, preferred locations, an ad-free experience, and support from our team'**
  String get premiumLandingDescriptionActiveNoAssistant;

  /// The word of nextConfig drawn in green: the action of the control
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get nextConfigAction;

  /// Over the config navigator's track, above the nav bar while connected: slide the thumb under it, or tap, to switch to the next config of the connection method in use. Shown as NEXT CONFIG OR GROUP. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'{action} CONFIG'**
  String nextConfig(String action);

  /// Config navigator: the word between nextConfig and configNavGroup, as in NEXT CONFIG OR GROUP. Drawn dimmer.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get configNavOr;

  /// Config navigator: over the far end of the track; sliding the thumb all the way there switches to the next group of connection methods. Keep it to one short word.
  ///
  /// In en, this message translates to:
  /// **'GROUP'**
  String get configNavGroup;

  /// Config navigator: over the start of the track once there is a config to go back to; sliding left goes to the previous config, all the way to the previous group. As short as possible, like an abbreviation.
  ///
  /// In en, this message translates to:
  /// **'PRV'**
  String get configNavPrevious;

  /// Config navigator, for screen readers: switches to the next config of the connection method in use
  ///
  /// In en, this message translates to:
  /// **'Next config'**
  String get configNavNextConfig;

  /// Config navigator, for screen readers: goes back to the previous config of the connection method in use
  ///
  /// In en, this message translates to:
  /// **'Previous config'**
  String get configNavPreviousConfig;

  /// Config navigator, for screen readers: switches to the next group of connection methods
  ///
  /// In en, this message translates to:
  /// **'Next group'**
  String get configNavNextGroup;

  /// Config navigator, for screen readers: goes back to the previous group of connection methods
  ///
  /// In en, this message translates to:
  /// **'Previous group'**
  String get configNavPreviousGroup;

  /// Name of the in-app support chat; the label of its round button on the home screen
  ///
  /// In en, this message translates to:
  /// **'Defyx Assistant'**
  String get assistantTitle;

  /// The assistant's first message, over every chat
  ///
  /// In en, this message translates to:
  /// **'Describe your issue in one message: what\'s wrong, what you\'ve tried, and which connection method you use. One complete message gets you the best answer, fastest.'**
  String get assistantGreeting;

  /// Hint in the chat's text field
  ///
  /// In en, this message translates to:
  /// **'Your whole question, in one message…'**
  String get assistantInputHint;

  /// Label of the chat's send button
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get assistantSend;

  /// Shown under the assistant's name while it writes its answer
  ///
  /// In en, this message translates to:
  /// **'Typing…'**
  String get assistantTyping;

  /// In place of a reply the assistant held back because a person has to answer
  ///
  /// In en, this message translates to:
  /// **'This needs a person from our team. Open a ticket and they\'ll answer you here.'**
  String get assistantHeld;

  /// Confirms that a question was handed off to support for an asynchronous reply.
  ///
  /// In en, this message translates to:
  /// **'We sent your message to support. Check back here for a reply. It may take some time.'**
  String get assistantForwarded;

  /// In place of a reply when the assistant was too busy
  ///
  /// In en, this message translates to:
  /// **'I\'m busy right now. Try again in a minute, or open a ticket.'**
  String get assistantBusy;

  /// In place of a reply when the assistant failed
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t answer right now. Try again later, or open a ticket.'**
  String get assistantFailed;

  /// Button under an answer: it solved the problem
  ///
  /// In en, this message translates to:
  /// **'Solved'**
  String get assistantSolved;

  /// Button under an answer: it did not help, so open a support ticket
  ///
  /// In en, this message translates to:
  /// **'Not solved, open a ticket'**
  String get assistantNotSolved;

  /// Button that opens a support ticket from the chat
  ///
  /// In en, this message translates to:
  /// **'Open a ticket'**
  String get assistantOpenTicket;

  /// Shown after the user marked an answer as solved
  ///
  /// In en, this message translates to:
  /// **'Glad it helped!'**
  String get assistantThanks;

  /// Note in the chat that a support ticket was opened
  ///
  /// In en, this message translates to:
  /// **'Ticket #{id} opened: {title}'**
  String assistantTicketOpened(int id, String title);

  /// Note in the chat that the support ticket is closed
  ///
  /// In en, this message translates to:
  /// **'Ticket #{id} is closed.'**
  String assistantTicketClosed(int id);

  /// Banner above the text field while a ticket from the chat is open
  ///
  /// In en, this message translates to:
  /// **'Our support team has your ticket. Messages you send now go to them, and their answers show up here.'**
  String get assistantTicketBanner;

  /// Name over messages written by the support team
  ///
  /// In en, this message translates to:
  /// **'Support team'**
  String get assistantSupportTeam;

  /// Shown while the chat signs in and loads
  ///
  /// In en, this message translates to:
  /// **'Getting the chat ready…'**
  String get assistantPreparing;

  /// Shown when the chat could not sign in or load
  ///
  /// In en, this message translates to:
  /// **'The chat couldn\'t start. Check your connection and try again.'**
  String get assistantStartFailed;

  /// Button to try loading the chat again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get assistantRetry;

  /// Shown when the chat is switched off on the server
  ///
  /// In en, this message translates to:
  /// **'The chat isn\'t available right now. You can still write to us with the ticket form.'**
  String get assistantOff;

  /// Button that opens the support ticket form on the website
  ///
  /// In en, this message translates to:
  /// **'Open the ticket form'**
  String get assistantOpenForm;

  /// Toast when a chat message could not be sent
  ///
  /// In en, this message translates to:
  /// **'Your message wasn\'t sent. Try again.'**
  String get assistantSendFailed;

  /// Toast when the user asked too many questions in an hour
  ///
  /// In en, this message translates to:
  /// **'You\'ve asked a lot this hour. Wait a little, or open a ticket.'**
  String get assistantTooMany;

  /// Who the assistant's messages are from, over each of them in the chat
  ///
  /// In en, this message translates to:
  /// **'DEFYX'**
  String get assistantName;

  /// Hint beside the assistant's round button on the home screen; tapping it opens the chat
  ///
  /// In en, this message translates to:
  /// **'Do you need any help?'**
  String get assistantHint;

  /// Small text under the chat: after 'More details': who answers for AI answers, who reads the chat, what not to send, what we keep and for how long. That answers can be wrong is said above it (assistantAiShortNotice)
  ///
  /// In en, this message translates to:
  /// **'We can\'t take responsibility for AI answers, and our team may read your chat. Don\'t send passwords or config links. We remove personal details, anonymize chats for training and delete them after 90 days.'**
  String get assistantAiNotice;

  /// Chip in the chat for users without Premium, in place of opening a ticket (tickets are for Premium users); opens the Premium screen
  ///
  /// In en, this message translates to:
  /// **'Get Premium'**
  String get assistantGetPremium;

  /// Under a shown answer, for users without Premium, in place of 'Not solved, open a ticket'; opens the Premium screen
  ///
  /// In en, this message translates to:
  /// **'Not solved, get Premium'**
  String get assistantNotSolvedPremium;

  /// In place of a reply that needs a person, for users without Premium
  ///
  /// In en, this message translates to:
  /// **'This needs a person from our team. With Premium, you can open a ticket and they\'ll answer you here.'**
  String get assistantHeldFree;

  /// In place of a reply when the assistant is busy or its line is full, for users without Premium, whose questions wait behind Premium users'
  ///
  /// In en, this message translates to:
  /// **'Lots of people are asking right now. Try again in a minute. Premium users\' questions are answered first.'**
  String get assistantBusyFree;

  /// In place of a reply that failed, for users without Premium
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t answer right now. Try again later.'**
  String get assistantFailedFree;

  /// Toast when a user without Premium asked too many questions in an hour
  ///
  /// In en, this message translates to:
  /// **'You\'ve asked a lot this hour. Wait a little.'**
  String get assistantTooManyFree;

  /// Shown to users without Premium when the chat is switched off on the server (the ticket form is for Premium users)
  ///
  /// In en, this message translates to:
  /// **'The chat isn\'t available right now. Try again later. With Premium, you can write to us with the ticket form.'**
  String get assistantOffFree;

  /// Toast when the server refused a ticket from the chat because the user has no Premium
  ///
  /// In en, this message translates to:
  /// **'Tickets are for Premium users.'**
  String get assistantTicketPremium;

  /// Label of the nav bar's VPN tab (the home screen)
  ///
  /// In en, this message translates to:
  /// **'VPN'**
  String get navVpn;

  /// Name of the full-screen stories (tips shown one after another); the info button's label while one waits
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get stories;

  /// Button on a story that opens its link
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get storyReadMore;

  /// Hint on a story until the user first holds it to pause
  ///
  /// In en, this message translates to:
  /// **'Hold to pause'**
  String get storyHoldToPause;

  /// Screen-reader label of a story's heart button
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get storyLike;

  /// Screen-reader label of a story's bell button
  ///
  /// In en, this message translates to:
  /// **'Don\'t show similar stories'**
  String get storyMute;

  /// Toast after tapping the bell of a story without a topic: it hides the story and tells the Growth Center to show it less
  ///
  /// In en, this message translates to:
  /// **'Don\'t show similar stories?'**
  String get storyMuteQuestion;

  /// Toast button: stop showing the story
  ///
  /// In en, this message translates to:
  /// **'Yes!'**
  String get storyMuteYes;

  /// Toast button: keep showing the story
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get storyMuteCancel;

  /// Toast after tapping the bell of a story that belongs to a topic (Figma Story#2)
  ///
  /// In en, this message translates to:
  /// **'Would you like to stop receiving stories from the {topic} topic?'**
  String storyMuteTopicQuestion(String topic);

  /// Title of the first-run setup wizard shown after the privacy notice
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get setupWizardTitle;

  /// Text under the setup wizard's title
  ///
  /// In en, this message translates to:
  /// **'For your first time using Defyx, these steps will guide you through the setup step by step.'**
  String get setupWizardIntro;

  /// Small label above each setup wizard step
  ///
  /// In en, this message translates to:
  /// **'STEP {number}'**
  String setupWizardStepLabel(int number);

  /// Setup wizard step: the VPN profile is created
  ///
  /// In en, this message translates to:
  /// **'Create Profile'**
  String get setupWizardStepProfile;

  /// Setup wizard step: connection settings (Flowline) are fetched
  ///
  /// In en, this message translates to:
  /// **'Fetch Flowline'**
  String get setupWizardStepFlowline;

  /// Setup wizard step: preferences are updated
  ///
  /// In en, this message translates to:
  /// **'Configuration'**
  String get setupWizardStepConfiguration;

  /// Button in a notification from the Defyx team that opens its link
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notificationOpenLink;

  /// Nav bar tab and title of the Insights screen (connection security and usage)
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// Insights headline while connected, after the Defyx logo text (empty where the language needs none)
  ///
  /// In en, this message translates to:
  /// **'is'**
  String get insightsHeadlineIs;

  /// Insights headline while connected, second line
  ///
  /// In en, this message translates to:
  /// **'yours to trust'**
  String get insightsHeadlineTrust;

  /// Insights checklist item
  ///
  /// In en, this message translates to:
  /// **'Connected to VPN'**
  String get insightsCheckConnected;

  /// Insights checklist item: the exit country differs from the device's own
  ///
  /// In en, this message translates to:
  /// **'Location is hidden'**
  String get insightsCheckLocation;

  /// Insights checklist item, in place of insightsCheckLocation: the VPN's exit is in the user's own country, while their IP address is hidden. Also the title of the sheet explaining it
  ///
  /// In en, this message translates to:
  /// **'Same country as you'**
  String get insightsCheckSameCountry;

  /// Insights checklist item: lookups go through the VPN's DNS
  ///
  /// In en, this message translates to:
  /// **'DNS is active'**
  String get insightsCheckDnsActive;

  /// Insights checklist item: no lookups leave outside the VPN
  ///
  /// In en, this message translates to:
  /// **'No DNS leaks'**
  String get insightsCheckNoDnsLeaks;

  /// Insights checklist item: sites see the VPN's address, not the device's
  ///
  /// In en, this message translates to:
  /// **'IP is hidden'**
  String get insightsCheckIpHidden;

  /// Screen-reader state of an Insights check that passed
  ///
  /// In en, this message translates to:
  /// **'passed'**
  String get insightsCheckPassed;

  /// Screen-reader state of an Insights check that failed
  ///
  /// In en, this message translates to:
  /// **'not protected'**
  String get insightsCheckFailed;

  /// Screen-reader state of an Insights check nothing measured yet
  ///
  /// In en, this message translates to:
  /// **'not checked yet'**
  String get insightsCheckUnknown;

  /// State of an Insights check whose answer is on its way; read out by screen readers and shown after the check's name in its sheet, as in: IP is hidden: still checking
  ///
  /// In en, this message translates to:
  /// **'still checking'**
  String get insightsCheckMeasuring;

  /// Insights: label above the bar chart of time protected each day
  ///
  /// In en, this message translates to:
  /// **'Last {days} days activity'**
  String insightsActivityDays(int days);

  /// Insights: label over the card with the data that went through Defyx in the last days, and title of the sheet explaining it
  ///
  /// In en, this message translates to:
  /// **'Data use'**
  String get insightsDataUse;

  /// Insights, data use: the row with what the apps on this device received and sent through the VPN
  ///
  /// In en, this message translates to:
  /// **'Your apps'**
  String get insightsDataUseApps;

  /// Insights, data use: the row with what Defyx needed for itself, to find a connection and keep it
  ///
  /// In en, this message translates to:
  /// **'Defyx itself'**
  String get insightsDataUseOwn;

  /// Insights, data use: the amount in the row insightsDataUseOwn, which is never fully known
  ///
  /// In en, this message translates to:
  /// **'at least {amount}'**
  String insightsDataUseAtLeast(String amount);

  /// Insights: sheet explaining insightsDataUse. The quoted word is the one of insightsDataUseAtLeast
  ///
  /// In en, this message translates to:
  /// **'What your apps received and sent through Defyx in the last {days} days. Defyx itself needs data too, to find a connection and keep it. It can\'t count all of that, so it says \"at least\".'**
  String insightsDataUseInfo(int days);

  /// Insights: label over the small card with two curves, what the apps sent and received in the last seconds, and title of the sheet explaining it. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Live data usage'**
  String get insightsLiveData;

  /// Insights: sheet explaining insightsLiveData
  ///
  /// In en, this message translates to:
  /// **'What your apps sent and received through Defyx in the last {seconds} seconds. While you\'re connected, it updates every few seconds.'**
  String insightsLiveDataInfo(int seconds);

  /// Insights: label over the small card with what the apps sent and received on each of the last 7 days, and title of the sheet explaining it. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Weekly usage'**
  String get insightsWeeklyUsage;

  /// Insights: sheet explaining insightsWeeklyUsage
  ///
  /// In en, this message translates to:
  /// **'What your apps sent and received through Defyx on each of the last {days} days. Tap a day to see its total.'**
  String insightsWeeklyUsageInfo(int days);

  /// Insights: under the lock on a card that only Premium users see, in capitals; a tap opens the Premium page. Screen readers hear it after the card's name, as in: Weekly usage: Premium only
  ///
  /// In en, this message translates to:
  /// **'Premium only'**
  String get insightsPremiumOnly;

  /// Insights: label of the card listing the methods used most
  ///
  /// In en, this message translates to:
  /// **'Top protocols'**
  String get insightsTopProtocols;

  /// Insights: label of the card listing the exit countries used most
  ///
  /// In en, this message translates to:
  /// **'Top locations'**
  String get insightsTopLocations;

  /// Insights: the last row of a top list, all the rest together
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get insightsOther;

  /// A duration in hours and minutes
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String insightsDuration(int hours, int minutes);

  /// A duration under an hour, in minutes
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String insightsMinutes(int minutes);

  /// Insights: shown instead of the chart before anything was recorded
  ///
  /// In en, this message translates to:
  /// **'No activity yet. Connect and it shows up here.'**
  String get insightsNoActivity;

  /// Insights: where the history is kept
  ///
  /// In en, this message translates to:
  /// **'Kept on this device only, for 14 days. Never sent anywhere.'**
  String get insightsPrivacyNote;

  /// Insights: button that deletes the history
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get insightsClearHistory;

  /// Insights: question before deleting the history
  ///
  /// In en, this message translates to:
  /// **'Delete the Defyx history on this device? You can\'t undo this.'**
  String get insightsClearConfirm;

  /// Insights: confirms deleting the history
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get insightsClearYes;

  /// Screen-reader label of the Insights shield while connected
  ///
  /// In en, this message translates to:
  /// **'Your connection is secure'**
  String get insightsSecure;

  /// Screen-reader label of the Insights shield while not connected
  ///
  /// In en, this message translates to:
  /// **'Your connection isn\'t secure'**
  String get insightsNotSecure;

  /// Insights: caption under the shield while not connected; tapping the shield connects
  ///
  /// In en, this message translates to:
  /// **'Tap the lock to connect'**
  String get insightsTapToConnect;

  /// Insights: title of the sheet explaining the shield
  ///
  /// In en, this message translates to:
  /// **'Your shield'**
  String get insightsShieldTitle;

  /// Insights: sheet explaining what the shield's colors mean
  ///
  /// In en, this message translates to:
  /// **'It turns green when you\'re connected and no check failed, and amber when you\'re not connected or a check failed. Tap a check to see what it means.'**
  String get insightsShieldInfo;

  /// Insights: sheet explaining the 'Connected to VPN' check
  ///
  /// In en, this message translates to:
  /// **'Your traffic goes through Defyx\'s encrypted tunnel, so your network can\'t read or change it.'**
  String get insightsCheckInfoConnected;

  /// Insights: sheet explaining the 'DNS is active' check
  ///
  /// In en, this message translates to:
  /// **'Website names are looked up through the tunnel, not by your internet provider, so it can\'t see which sites you open.'**
  String get insightsCheckInfoDnsActive;

  /// Insights: sheet explaining the 'No DNS leaks' check, measured by the core with Defyx's own leak-test service; unticked until it has run
  ///
  /// In en, this message translates to:
  /// **'Makes sure no website lookup slips out past the tunnel to your internet provider. While you\'re connected, Defyx tests this with its own service; until the test has run, the check stays unticked.'**
  String get insightsCheckInfoNoDnsLeaks;

  /// Insights: sheet explaining the 'Location is hidden' check
  ///
  /// In en, this message translates to:
  /// **'Websites see a different country than the one you\'re in.'**
  String get insightsCheckInfoLocation;

  /// Insights: sheet explaining insightsCheckSameCountry. The app has no country picker, so it only says what a server elsewhere does
  ///
  /// In en, this message translates to:
  /// **'The VPN server is in your own country. Websites see its address, not yours, but they still see the same country. A server in another country hides that too.'**
  String get insightsCheckInfoSameCountry;

  /// Insights: sheet explaining the 'IP is hidden' check
  ///
  /// In en, this message translates to:
  /// **'Websites see the VPN\'s address, not your own.'**
  String get insightsCheckInfoIpHidden;

  /// Insights: in a check's sheet, where the check stands now; state is insightsCheckPassed, insightsCheckFailed or insightsCheckUnknown
  ///
  /// In en, this message translates to:
  /// **'Right now: {state}'**
  String insightsCheckNow(String state);

  /// Insights: sheet explaining the daily activity chart
  ///
  /// In en, this message translates to:
  /// **'How long Defyx protected you on each of the last {days} days. Tap a bar to see that day.'**
  String insightsActivityInfo(int days);

  /// Insights: sheet explaining the top protocols card
  ///
  /// In en, this message translates to:
  /// **'The connection methods that protected you the longest. Defyx picks the one that works best on your network.'**
  String get insightsTopProtocolsInfo;

  /// Insights: sheet explaining the top locations card
  ///
  /// In en, this message translates to:
  /// **'The countries your traffic left from, longest first.'**
  String get insightsTopLocationsInfo;

  /// Insights: screen-reader label of a section heading that opens its explanation
  ///
  /// In en, this message translates to:
  /// **'About {part}'**
  String insightsAboutPart(String part);

  /// Insights: note under the headline that Insights is a Premium feature, free for everyone for a while; opens the Premium tab
  ///
  /// In en, this message translates to:
  /// **'Premium feature, free for now'**
  String get insightsPremiumFreeNow;

  /// Premium tab: feature badge for the Insights screen
  ///
  /// In en, this message translates to:
  /// **'CONNECTION INSIGHTS'**
  String get premiumFeatureInsights;

  /// Premium tab: small note on the Insights badge, free for everyone for a while
  ///
  /// In en, this message translates to:
  /// **'FREE FOR NOW'**
  String get premiumFeatureFreeNow;

  /// In place of the chat for users without Premium, with a Get Premium button
  ///
  /// In en, this message translates to:
  /// **'Defyx Assistant is part of Premium: quick answers from our AI, and a support ticket to our team when you need a person.'**
  String get assistantPremiumOnly;

  /// Privacy: switch that sends the account (balance, orders, payments, tickets) and device with each question to the assistant
  ///
  /// In en, this message translates to:
  /// **'Share account & device info'**
  String get assistantShareDetails;

  /// Privacy: under the assistant's switch for account and device info, what it sees with each question
  ///
  /// In en, this message translates to:
  /// **'When you ask the assistant, it sees your balance, orders, payments, tickets and device.'**
  String get assistantShareDetailsNote;

  /// Privacy: switch that allows anonymized chats to improve the assistant
  ///
  /// In en, this message translates to:
  /// **'Help improve AI'**
  String get assistantHelpImprove;

  /// Privacy: under the Help improve AI switch
  ///
  /// In en, this message translates to:
  /// **'Anonymized chats help us improve the assistant.'**
  String get assistantHelpImproveNote;

  /// Privacy: heading over the assistant's two switches, shown in capitals
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get settingsAssistantSection;

  /// Before More details under the assistant chat's text field
  ///
  /// In en, this message translates to:
  /// **'AI Answers can be wrong!'**
  String get assistantAiShortNotice;

  /// Under the assistant chat's text field, underlined after the short AI note: opens the share and help-improve switches, the note that answers come from AI, and the privacy policy link
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get assistantMoreDetails;

  /// Title of the dialog before a ticket is opened from the chat
  ///
  /// In en, this message translates to:
  /// **'Open a ticket?'**
  String get assistantTicketTitle;

  /// Text of the dialog before a ticket is opened from the chat
  ///
  /// In en, this message translates to:
  /// **'Our support team will read this chat and answer you here.'**
  String get assistantTicketBody;

  /// In the ticket dialog, under its text: the app's settings are sent too, without names of apps or websites
  ///
  /// In en, this message translates to:
  /// **'Your app settings go along, so we can help faster. Apps and sites you picked are only counted, not named.'**
  String get assistantTicketSettings;

  /// Checkbox in the ticket dialog: attach the app's logs, cleaned on the device
  ///
  /// In en, this message translates to:
  /// **'Attach app logs (IPs, servers and keys are removed)'**
  String get assistantAttachLogs;

  /// Button that opens the ticket in the ticket dialog
  ///
  /// In en, this message translates to:
  /// **'Open ticket'**
  String get assistantTicketConfirm;

  /// Premium tab - feature badge
  ///
  /// In en, this message translates to:
  /// **'PRIORITY AI SUPPORT'**
  String get premiumFeatureAiAssistant;

  /// Premium tab - feature badge
  ///
  /// In en, this message translates to:
  /// **'SUPPORT TICKETS'**
  String get premiumFeatureSupportTickets;

  /// Over the faded example chat shown to users without Premium
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get assistantTeaserExample;

  /// The user's question in the example chat shown to users without Premium
  ///
  /// In en, this message translates to:
  /// **'My VPN connects but no sites open.'**
  String get assistantTeaserQuestion;

  /// The assistant's answer in the example chat shown to users without Premium
  ///
  /// In en, this message translates to:
  /// **'Try another connection method in Settings, then connect again. If it still doesn\'t work, our team can take a look.'**
  String get assistantTeaserAnswer;

  /// Insights: title of the sheet explaining the Connected check when it passed
  ///
  /// In en, this message translates to:
  /// **'You\'re connected to a VPN'**
  String get insightsTitleConnectedPassed;

  /// Insights: title of the sheet explaining the Connected check when it failed
  ///
  /// In en, this message translates to:
  /// **'You\'re not connected to a VPN'**
  String get insightsTitleConnectedFailed;

  /// Insights: title of the sheet explaining the DnsActive check when it passed
  ///
  /// In en, this message translates to:
  /// **'DNS is enabled'**
  String get insightsTitleDnsActivePassed;

  /// Insights: title of the sheet explaining the DnsActive check when it failed
  ///
  /// In en, this message translates to:
  /// **'DNS is disabled'**
  String get insightsTitleDnsActiveFailed;

  /// Insights: title of the sheet explaining the NoDnsLeaks check when it passed
  ///
  /// In en, this message translates to:
  /// **'No DNS leaks'**
  String get insightsTitleNoDnsLeaksPassed;

  /// Insights: title of the sheet explaining the NoDnsLeaks check when it failed
  ///
  /// In en, this message translates to:
  /// **'Your DNS is leaking'**
  String get insightsTitleNoDnsLeaksFailed;

  /// Insights: title of the sheet explaining the Location check when it passed
  ///
  /// In en, this message translates to:
  /// **'Your location is hidden'**
  String get insightsTitleLocationPassed;

  /// Insights: title of the sheet explaining the Location check when it failed
  ///
  /// In en, this message translates to:
  /// **'Your location is exposed'**
  String get insightsTitleLocationFailed;

  /// Insights: title of the sheet explaining the IpHidden check when it passed
  ///
  /// In en, this message translates to:
  /// **'Your IP is hidden'**
  String get insightsTitleIpHiddenPassed;

  /// Insights: title of the sheet explaining the IpHidden check when it failed
  ///
  /// In en, this message translates to:
  /// **'Your IP is exposed'**
  String get insightsTitleIpHiddenFailed;

  /// Button that goes ahead with what a toast asks, such as clearing the Insights history
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// In place of the typing dots while the question waits in line for the assistant
  ///
  /// In en, this message translates to:
  /// **'Lots of questions right now. You\'re number {position} in line, {minutes, plural, =1{about a minute} other{about {minutes} minutes}} to go. You can close the chat: your answer will be here.'**
  String assistantInLine(int position, num minutes);

  /// Added under the place in line for users without Premium
  ///
  /// In en, this message translates to:
  /// **'Premium users\' questions are answered first.'**
  String get assistantInLineFree;

  /// Under the status after a failed connect, when the core found that only connections abroad are cut
  ///
  /// In en, this message translates to:
  /// **'Internet abroad is cut right now. It\'s not your device.'**
  String get networkStatusCut;

  /// Under the status after a failed connect, when the core found the device has no internet at all
  ///
  /// In en, this message translates to:
  /// **'No internet. Check your Wi-Fi or mobile data.'**
  String get networkStatusOffline;

  /// Under the status after a failed connect, while Deep Scan is off: it gives every method more time and goes on trying. deepScan is settingsDeepScan, the switch's name in the settings.
  ///
  /// In en, this message translates to:
  /// **'Weak internet? Turn on {deepScan} in the settings and try again.'**
  String failedTryDeepScan(String deepScan);

  /// Under the status after a failed connect, when the user has switched off every built-in connection method. reset is settingsResetToDefault, the button under the methods in the settings.
  ///
  /// In en, this message translates to:
  /// **'The built-in methods are off. Tap {reset} in the settings to turn them on.'**
  String failedBuiltInOff(String reset);

  /// Toast 9 seconds after a connect, asking whether the configuration in use works well
  ///
  /// In en, this message translates to:
  /// **'How was your connection quality?'**
  String get configFeedbackQuestion;

  /// Toast button: the configuration works well
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get configFeedbackLike;

  /// Toast button: the configuration doesn't work well
  ///
  /// In en, this message translates to:
  /// **'Dislike'**
  String get configFeedbackDislike;

  /// Health checks: switch that lets the core check the connection's quality by itself, which uses a little data
  ///
  /// In en, this message translates to:
  /// **'Automatic checks'**
  String get settingsQualityChecks;

  /// Under the Automatic checks switch: what the checks are good for and what they cost
  ///
  /// In en, this message translates to:
  /// **'Uses a little extra data to notice sooner when your connection gets slow or stops working, and offers the next config. At most a few MB a day. Pauses by itself on mobile data.'**
  String get settingsQualityChecksNote;

  /// Health checks: switch for the question how good the configuration is, after a connect
  ///
  /// In en, this message translates to:
  /// **'Connection feedback'**
  String get settingsConfigFeedback;

  /// Health checks: under the Connection feedback switch
  ///
  /// In en, this message translates to:
  /// **'Asks how good your connection is, shortly after you connect.'**
  String get settingsConfigFeedbackNote;

  /// Toast while connected, and Android's VPN notification, when the core found the connection slow: offers the config navigator's next config
  ///
  /// In en, this message translates to:
  /// **'This connection is slow. Try the next config for a faster one.'**
  String get slowConnectionOffer;

  /// Toast while connected, and Android's VPN notification, when the core found that the connection is up but the apps get no answers through it: offers the config navigator's next config
  ///
  /// In en, this message translates to:
  /// **'You\'re connected, but your apps get no answers. Try the next config.'**
  String get failingConnectionOffer;

  /// Toast while connected, and Android's VPN notification, when the core found that the connection carries nothing any more: offers the config navigator's next config
  ///
  /// In en, this message translates to:
  /// **'This connection stopped working. Try the next config.'**
  String get deadConnectionOffer;

  /// slowConnectionOffer when there is no other config: offers to connect again
  ///
  /// In en, this message translates to:
  /// **'This connection is slow. Connecting again may help.'**
  String get slowConnectionAgain;

  /// failingConnectionOffer when there is no other config: offers to connect again
  ///
  /// In en, this message translates to:
  /// **'You\'re connected, but your apps get no answers. Connecting again may help.'**
  String get failingConnectionAgain;

  /// deadConnectionOffer when there is no other config: offers to connect again
  ///
  /// In en, this message translates to:
  /// **'This connection stopped working. Connect again.'**
  String get deadConnectionAgain;

  /// Button of the slow, failing and dead connection's toast and notification: moves to the next config, as the config navigator's NEXT does
  ///
  /// In en, this message translates to:
  /// **'Next config'**
  String get slowConnectionNext;

  /// Button of the slow, failing and dead connection's toast and notification when there is no other config: connects again
  ///
  /// In en, this message translates to:
  /// **'Connect again'**
  String get connectAgain;

  /// Button of the slow, failing and dead connection's toast: keeps this config
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get slowConnectionNotNow;

  /// Android's VPN notification while connected; method is a connection method or a country
  ///
  /// In en, this message translates to:
  /// **'Connected by {method}'**
  String vpnNoticeConnected(String method);

  /// Android's VPN notification when the VPN could not be set up
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get vpnNoticeFailed;

  /// Android's notification after Next config in the VPN notification found no config that connects: the VPN is off now
  ///
  /// In en, this message translates to:
  /// **'No config connected. Open Defyx to try again.'**
  String get vpnNoticeNothingConnected;

  /// The name, in Android's settings, of the notifications that pop up when the connection turns bad
  ///
  /// In en, this message translates to:
  /// **'Connection problems'**
  String get vpnNoticeAlerts;

  /// The assistant's first message once the chat has the support form
  ///
  /// In en, this message translates to:
  /// **'Write everything in one message, press “Send”, then wait for the answer. You don\'t need to write again.'**
  String get supportFormGreeting;

  /// For screen readers: names the three steps under the chat
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get supportFormSteps;

  /// Step 1 of 3 under the chat
  ///
  /// In en, this message translates to:
  /// **'Write everything'**
  String get supportFormStepWrite;

  /// Step 2 of 3 under the chat; the button reads assistantSend
  ///
  /// In en, this message translates to:
  /// **'Press “Send”'**
  String get supportFormStepSend;

  /// Step 3 of 3 under the chat: the assistant answers
  ///
  /// In en, this message translates to:
  /// **'Wait for the answer'**
  String get supportFormStepWait;

  /// Step 3 of 3 under the chat: the support team answers a ticket
  ///
  /// In en, this message translates to:
  /// **'Wait for support\'s answer'**
  String get supportFormStepWaitSupport;

  /// The form's first question, over the topics
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get supportFormTopic;

  /// Passes over a quick question of the form
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get supportFormSkip;

  /// Over what helps to write in the question
  ///
  /// In en, this message translates to:
  /// **'Helpful to know:'**
  String get supportFormHints;

  /// What helps to write in the question
  ///
  /// In en, this message translates to:
  /// **'What happened, and since when?'**
  String get supportFormHintWhat;

  /// What helps to write in the question
  ///
  /// In en, this message translates to:
  /// **'The exact error text, if there is one'**
  String get supportFormHintError;

  /// What helps to write in the question
  ///
  /// In en, this message translates to:
  /// **'What have you already tried?'**
  String get supportFormHintTried;

  /// Hint in the form's text field
  ///
  /// In en, this message translates to:
  /// **'Write everything here…'**
  String get supportFormMessage;

  /// Under the text field while it holds text
  ///
  /// In en, this message translates to:
  /// **'Not sent yet. Add anything missing, then press “Send”.'**
  String get supportFormNotSent;

  /// After pressing Send on a question of a few characters
  ///
  /// In en, this message translates to:
  /// **'Write a little more: what happened, and since when?'**
  String get supportFormTooShort;

  /// Under a sent question, until the assistant answers
  ///
  /// In en, this message translates to:
  /// **'✅ Your question is sent. The answer will come here, so you don\'t need to write again.'**
  String get supportFormQuestionSent;

  /// Over the text field under an answer
  ///
  /// In en, this message translates to:
  /// **'Is something missing? Write it in one message, then press “Send”.'**
  String get supportFormFollowUp;

  /// Button that opens the form for another question
  ///
  /// In en, this message translates to:
  /// **'New question'**
  String get supportFormNewQuestion;

  /// Button on a sent ticket: adds one more message, once
  ///
  /// In en, this message translates to:
  /// **'I forgot something'**
  String get supportFormForgot;

  /// Over the text field after pressing supportFormForgot
  ///
  /// In en, this message translates to:
  /// **'What did you forget? Write it in one message, then press “Send”. You can do this once.'**
  String get supportFormForgotPrompt;

  /// While support has the ticket
  ///
  /// In en, this message translates to:
  /// **'Ticket #{id} is with support. Please wait for the answer. It will come here, so you don\'t need to write again.'**
  String supportFormWaiting(int id);

  /// Once support answered the ticket
  ///
  /// In en, this message translates to:
  /// **'Support answered ticket #{id}.'**
  String supportFormAnswered(int id);

  /// Over the text field once support answered
  ///
  /// In en, this message translates to:
  /// **'Still need help? Write everything in one message, then press “Send” and wait for support\'s answer.'**
  String get supportFormReplyPrompt;

  /// Toast: a message or a new ticket was refused, as a ticket waits for support
  ///
  /// In en, this message translates to:
  /// **'This wasn\'t sent. Your ticket is with support, please wait for the answer.'**
  String get supportFormHeldBack;

  /// Toast: the message was refused, as the ticket was closed
  ///
  /// In en, this message translates to:
  /// **'That ticket is closed. If you still need help, ask a new question.'**
  String get supportFormClosed;

  /// In the dialog before a question becomes a ticket
  ///
  /// In en, this message translates to:
  /// **'Your question goes to our support team as you wrote it. Then wait for their answer here: you don\'t need to write again.'**
  String get supportFormTicketBody;

  /// Button in the dialog before a question becomes a ticket
  ///
  /// In en, this message translates to:
  /// **'Send ticket'**
  String get supportFormTicketSend;

  /// Row under the title of the log, and dialog title: crashes of earlier runs kept on the device
  ///
  /// In en, this message translates to:
  /// **'Crash Logs'**
  String get crashLogs;

  /// Crash Logs dialog: under the title
  ///
  /// In en, this message translates to:
  /// **'Crashes from earlier runs, kept only on this device. Copy them to send to support.'**
  String get crashLogsNote;

  /// Crash Logs dialog: shown when no crash is kept
  ///
  /// In en, this message translates to:
  /// **'No crashes recorded on this device.'**
  String get crashLogsEmpty;

  /// Toast after copying the crash logs
  ///
  /// In en, this message translates to:
  /// **'Crash logs copied to clipboard'**
  String get crashLogsCopied;

  /// Crash Logs dialog: heading of a crash of the VPN core, which ended the app
  ///
  /// In en, this message translates to:
  /// **'Core crash'**
  String get crashLogCore;

  /// Crash Logs dialog: heading of a crash of the iOS or macOS VPN tunnel extension
  ///
  /// In en, this message translates to:
  /// **'Tunnel crash'**
  String get crashLogTunnel;

  /// Crash Logs dialog: heading of an error the VPN core recovered from without ending the app
  ///
  /// In en, this message translates to:
  /// **'Core error, app kept running'**
  String get crashLogRecovered;

  /// Screen readers: the VPN is disconnecting
  ///
  /// In en, this message translates to:
  /// **'Disconnecting'**
  String get spokenDisconnecting;

  /// Screen readers: the app's VPN part stopped working
  ///
  /// In en, this message translates to:
  /// **'The VPN isn\'t working'**
  String get spokenCoreDown;

  /// Screen readers: name of the shield button while the app is trying to connect
  ///
  /// In en, this message translates to:
  /// **'Stop connecting'**
  String get spokenStopConnecting;

  /// Screen readers: which config is being tried, out of how many
  ///
  /// In en, this message translates to:
  /// **'Config {step} of {total}'**
  String spokenConfigStep(int step, int total);

  /// Screen readers: which config is being tried, when there is no telling how many there are
  ///
  /// In en, this message translates to:
  /// **'Config {step}'**
  String spokenConfigStepOnly(int step);

  /// Screen readers: how long the VPN has been connected
  ///
  /// In en, this message translates to:
  /// **'Connected for {hours, plural, =0{} =1{1 hour and } other{{hours} hours and }}{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String spokenConnectedFor(int hours, int minutes);

  /// Screen readers: the country the flag on the home screen shows
  ///
  /// In en, this message translates to:
  /// **'Location: {country}'**
  String spokenLocation(String country);

  /// Screen readers: the ping on the home screen
  ///
  /// In en, this message translates to:
  /// **'Ping: {ms} milliseconds'**
  String spokenPing(String ms);

  /// Screen readers: the ping on the home screen while it is measured
  ///
  /// In en, this message translates to:
  /// **'Measuring the ping'**
  String get spokenPingMeasuring;

  /// Screen readers: what pressing the ping does
  ///
  /// In en, this message translates to:
  /// **'Measures it again'**
  String get spokenPingAgain;

  /// Screen readers: name of the speed test's start button
  ///
  /// In en, this message translates to:
  /// **'Start the speed test'**
  String get spokenStartSpeedTest;

  /// Screen readers: what pressing the speed gauge does while a test runs
  ///
  /// In en, this message translates to:
  /// **'Stops the speed test'**
  String get spokenStopSpeedTest;

  /// Screen readers: name of a button with only a refresh icon
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get spokenRefresh;

  /// Screen readers: name of a button with only a plus icon
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get spokenAdd;

  /// Screen readers: name of the × button beside an entry
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String spokenRemove(String name);

  /// Screen readers: name of the eye button in a password field
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get spokenShowPassword;

  /// Screen readers: name of the eye button in a password field that shows the password
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get spokenHidePassword;

  /// Screen readers: pressing a story opens the next one
  ///
  /// In en, this message translates to:
  /// **'Next story'**
  String get spokenNextStory;

  /// Screen readers: action on a story that opens the one before it
  ///
  /// In en, this message translates to:
  /// **'Previous story'**
  String get spokenPreviousStory;

  /// Screen readers: the ad on the home screen
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get spokenAd;

  /// Screen readers: what pressing a link to copy does
  ///
  /// In en, this message translates to:
  /// **'Copies it'**
  String get spokenCopies;

  /// Screen readers: said once the link is copied
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get spokenCopied;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa', 'ru', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
