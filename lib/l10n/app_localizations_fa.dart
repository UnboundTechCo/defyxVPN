// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'Defyx VPN';

  @override
  String get headerTitleFirst => '';

  @override
  String get headerTitleRest => 'دیفیکس';

  @override
  String get splashSubtitle =>
      'ساخته‌شده برای دسترسی امن به اینترنت،\nبرای همه، در همه‌جا';

  @override
  String get connect => 'اتصال';

  @override
  String get disconnect => 'قطع اتصال';

  @override
  String get connected => 'متصل';

  @override
  String get disconnected => 'قطع';

  @override
  String get connecting => 'درحال اتصال';

  @override
  String connectingVia(String groupName) {
    return 'درحال اتصال از طریق $groupName';
  }

  @override
  String get switchingMethod => 'در حال تغییر متد';

  @override
  String get speedTest => 'تست سرعت';

  @override
  String get download => 'دانلود';

  @override
  String get upload => 'آپلود';

  @override
  String get ping => 'پینگ';

  @override
  String get latency => 'تأخیر';

  @override
  String get jitter => 'جیتر';

  @override
  String get packetLoss => 'افت بسته';

  @override
  String get tapHere => 'اینجا ضربه بزن';

  @override
  String get settings => 'ترجیحات';

  @override
  String get introduction => 'معرفی';

  @override
  String get privacyPolicy => 'سیاست حریم خصوصی';

  @override
  String get termsAndConditions => 'شرایط و ضوابط';

  @override
  String get ourWebsite => 'وب‌سایت ما';

  @override
  String get marketplace => 'مارکت‌پلیس';

  @override
  String get support => 'پشتیبانی';

  @override
  String get telegramBot => 'ربات تلگرام';

  @override
  String get sourceCode => 'کد منبع';

  @override
  String get openSourceLicenses => 'مجوزهای متن‌باز';

  @override
  String get betaCommunity => 'انجمن بتا';

  @override
  String get close => 'بستن';

  @override
  String get copyLogs => 'کپی لاگ‌ها';

  @override
  String get logsCopied => 'لاگ‌ها در کلیپ‌بورد کپی شد';

  @override
  String get appLogs => 'لاگ‌ها';

  @override
  String get appLogsEmpty => 'هنوز لاگی ثبت نشده.';

  @override
  String get autoRefresh => 'تازه‌سازی خودکار';

  @override
  String get clear => 'پاک کردن';

  @override
  String get quickMenu => 'منوی سریع';

  @override
  String get noInternet => 'اینترنت در دسترس نیست';

  @override
  String get error => 'خطا';

  @override
  String get loading => 'درحال بارگیری';

  @override
  String get analyzing => 'درحال بررسی';

  @override
  String get mbps => 'Mbps';

  @override
  String get ms => 'ms';

  @override
  String get language => 'زبان';

  @override
  String get tips => 'نکات';

  @override
  String get english => 'English (انگلیسی)';

  @override
  String get chinese => '中文 (چینی)';

  @override
  String get persian => 'فارسی';

  @override
  String get russian => 'Русский (روسی)';

  @override
  String get gotIt => 'متوجه شدم';

  @override
  String get learnMore => 'اطلاعات بیشتر';

  @override
  String get defyxGoal =>
      'هدف دیفیکس اینه که دسترسی امن به اطلاعات عمومی رو تضمین کنه و تجربه‌ای آزاد از وب‌گردی فراهم بشه.';

  @override
  String get statusIsChilling => 'درحال استراحته';

  @override
  String get statusIs => '';

  @override
  String get statusFailed => 'موفق نشد.';

  @override
  String get statusHas => '';

  @override
  String get statusIsReturning => 'درحال برگشت';

  @override
  String get statusToStandbyMode => 'به حالت آماده‌به‌کاره';

  @override
  String get statusPluggingIn => 'درحال اتصاله ...';

  @override
  String get statusPoweredUp => 'روشن و آماده‌س';

  @override
  String get statusDoingScience => 'مشغول آزمایشه ...';

  @override
  String get statusExitedMatrix => 'از ماتریکس خارج شده';

  @override
  String get statusSorry => 'متأسفیم :(';

  @override
  String get statusConnectAlready => 'همین حالا وصل‌شو';

  @override
  String get statusTestingSpeed => 'مشغول تست‌ گرفتنه ...';

  @override
  String get statusIsReady => 'برای';

  @override
  String get statusIsInTrouble => 'به دردسر افتاده.';

  @override
  String get statusDXcoreDown => 'DXcore از کار افتاده.';

  @override
  String get statusToSpeedTest => 'تست سرعت آماده‌س';

  @override
  String get statusYoursToShape => 'توی مشتته';

  @override
  String get settingsConnectionMethod => 'متد اتصال';

  @override
  String get settingsEscapeMode => 'حالت عبور از فیلترینگ';

  @override
  String get settingsDestination => 'مقصد';

  @override
  String get settingsSplitTunnel => 'تفکیک ترافیک';

  @override
  String get settingsKillSwitch => 'قطع اضطراری';

  @override
  String get settingsDeepScan => 'اسکن عمیق';

  @override
  String get settingsIncluded => 'فقط انتخاب‌شده‌ها';

  @override
  String get splitTunnelPreferences => 'ترجیحات';

  @override
  String get splitTunnelModeOff => 'خاموش';

  @override
  String get splitTunnelModeExclude => 'به‌جز موارد انتخاب‌شده';

  @override
  String get splitTunnelModeOnly => 'فقط موارد انتخاب‌شده';

  @override
  String get splitTunnelReconnectNote =>
      'تغییرات تفکیک ترافیک بعد از اتصال، یا اتصال مجدد اعمال میشه.';

  @override
  String get splitTunnelTabAddresses => 'آدرس‌ها';

  @override
  String get splitTunnelTabApps => 'برنامه‌ها';

  @override
  String get pressBackAgainToExit => 'برای خروج، دوباره دکمه بازگشت رو بزن';

  @override
  String get splitTunnelSearch => 'جستجو';

  @override
  String get splitTunnelOptions => 'گزینه‌ها';

  @override
  String get splitTunnelImportApps => 'وارد کردن';

  @override
  String get splitTunnelExportApps => 'خروجی گرفتن';

  @override
  String get splitTunnelAppsCopied => 'تنظیمات کپی شد';

  @override
  String get splitTunnelAppsImported => 'تنظیمات وارد شد';

  @override
  String get splitTunnelAppsClipboardEmpty =>
      'کلیپ‌بورد لیست تفکیک ترافیک نداره';

  @override
  String get splitTunnelAppsClipboardFailed => 'کلیپ‌بورد در دسترس نیست';

  @override
  String get splitTunnelAppsParseFailed => 'این لیست رو نمی‌تونم وارد کنم';

  @override
  String get splitTunnelAddressHint => 'اینجا تایپ کن ...';

  @override
  String get splitTunnelInvalidDomain =>
      'یک دامنه معتبر وارد کن؛ مثلاً example.com';

  @override
  String get splitTunnelInvalidGeoip =>
      'کد کشور، آدرس IP یا محدوده CIDR وارد کن، مثلاً ir، 8.8.8.8 یا 10.0.0.0/8';

  @override
  String get splitTunnelAppHint => 'مسیر رو بنویس، یا انتخاب کن ...';

  @override
  String get splitTunnelBrowseFile => 'انتخاب فایل';

  @override
  String get splitTunnelBrowseFolder => 'انتخاب پوشه';

  @override
  String get splitTunnelNoApps => 'برنامه‌ای پیدا نشد';

  @override
  String get splitTunnelTabCountry => 'کشورها';

  @override
  String get splitTunnelGeoSitesEmpty => 'کشوری پیدا نشد';

  @override
  String get splitTunnelGeoSitesLoadFailed =>
      'لیست کشورها لود نشد. اینترنتت رو چک کن و دوباره امتحان کن.';

  @override
  String get splitTunnelGeoSitesRetry => 'دوباره امتحان کن';

  @override
  String get settingsExcluded => 'به‌جز انتخاب‌شده‌ها';

  @override
  String get settingsAtLeastOneCoreRequired =>
      'دست‌کم یه متد اتصال باید فعال بمونه';

  @override
  String get settingsResetToDefault => 'ریست';

  @override
  String get settingsAppGroup => 'برنامه';

  @override
  String get settingsHealthChecks => 'بررسی سلامت اتصال';

  @override
  String get settingsPrivacy => 'حریم خصوصی';

  @override
  String get settingsAutoDetect => 'تشخیص خودکار';

  @override
  String get settingsHapticFeedback => 'بازخورد لمسی';

  @override
  String get offlineFlowlineMessage =>
      'به‌روزرسانی فلولاین متوقف شده، چون الان از نسخه‌ی آفلاین استفاده میشه.';

  @override
  String get offlineFlowlineUndo => 'برگردوندن';

  @override
  String get updateAvailable => 'به‌روزرسانی در دسترسه';

  @override
  String get updateRequired => 'به‌روزرسانی الزامیه';

  @override
  String get updateOptionalMessage =>
      'برای استفاده بهتر از برنامه و لذت‌بردن از آخرین بهبودها، لطفاً به جدیدترین نسخه به‌روزرسانی کن.';

  @override
  String get updateRequiredMessage =>
      'برای ادامه استفاده از دیفیکس، لطفاً به آخرین نسخه به‌روزرسانی کن. این به‌روزرسانی شامل بهبودهای مهمیه، که برای عملکرد درست برنامه ضروریه.';

  @override
  String updateDownloadSize(String size) {
    return 'حجم دانلود: $size مگابایت';
  }

  @override
  String get updateDownloading =>
      'داریم به‌روزرسانی رو دانلود می‌کنیم. آماده که شد، خبرت می‌کنیم.';

  @override
  String updateDownloadProgress(int percent) {
    return 'داره دانلود می‌شه… $percent٪';
  }

  @override
  String get updateReadyToInstall =>
      'به‌روزرسانی دانلود شد. برای نصبش، Defyx رو ری‌استارت کن.';

  @override
  String get updateRestart => 'ری‌استارت';

  @override
  String get updateNow => 'به‌روزرسانی';

  @override
  String get notNow => 'بعداً';

  @override
  String get updateMethods => 'به‌روزرسانی متدها';

  @override
  String get importConfig => 'وارد کردن کانفیگ';

  @override
  String get configImportDone => 'کانفیگت الان توی لیسته.';

  @override
  String get configImportEmpty =>
      'توی این فایل کانفیگ فعالی نیست، فقط متدهای پیشفرض هست.';

  @override
  String get configImportFailed =>
      'این فایل باز نمیشه. دوباره دانلودش کن و امتحان کن.';

  @override
  String get importedConfigsNotice =>
      'از یه فایل کانفیگ وارد کردی. وقتی ازشون استفاده کنی، صاحبشون این دستگاه رو توی لیستش می‌بینه.';

  @override
  String get importedConfigsRemove => 'حذف';

  @override
  String get importedConfigsDeviceLimit =>
      'این اشتراک روی همه‌ی دستگاه‌هایی که اجازه داره استفاده میشه، برای همین کانفیگ‌هاش از لیستت حذف شد.';

  @override
  String get importedConfigsDeviceRemoved =>
      'صاحب این کانفیگ‌ها دستگاهت رو حذف کرده، برای همین از لیستت حذف شدن.';

  @override
  String get importedConfigsRemoveQuestion =>
      'کانفیگ‌هایی که وارد کردی حذف بشن؟ برای استفاده‌ی دوباره، فایلشون رو لازم داری.';

  @override
  String get synchronization => 'همگام‌سازی';

  @override
  String get settingsDonation => 'حمایت مالی';

  @override
  String get settingsDonationDescription =>
      'به ما کمک کنین تا دیوارهای سانسور دیجیتال و فیلترینگ اینترنت رو فرو بریزیم.';

  @override
  String get settingsTrainingCenter => 'مرکز آموزش';

  @override
  String get settingsTrainingCenterDescription =>
      'نحوه استفاده از دیفیکس رو از طریق راهنماهای یوتیوب آموزش ببین.';

  @override
  String get authenticationRequired => 'احراز هویت لازمه';

  @override
  String get premiumLoginDescription =>
      'برای دسترسی به اشتراک‌های پریمیوم خودتون باید از طریق وب‌سایت دیفیکس وارد حساب شده، یا حساب جدید بسازین.';

  @override
  String get email => 'ایمیل';

  @override
  String get emailHint => 'example@domain.com';

  @override
  String get emailValidation => 'لطفاً ایمیلت رو وارد کن';

  @override
  String get password => 'رمز عبور';

  @override
  String get passwordHint => 'رمز عبورت رو وارد کن';

  @override
  String get passwordValidation => 'لطفاً رمز عبورت رو وارد کن';

  @override
  String get passwordMinLength => 'رمز عبور باید حداقل ۶ کاراکتر باشه';

  @override
  String get login => 'ورود';

  @override
  String get noAccount => 'حساب کاربری نداری؟';

  @override
  String get signUp => 'ثبت‌نام';

  @override
  String get loginFailed =>
      'ورود ناموفق بود. لطفاً اطلاعات ورودت رو بررسی کن و دوباره تلاش کن.';

  @override
  String get loginServerUnreachable =>
      'به سرورمون نرسیدیم. اینترنتت رو چک کن، یا اول وصل شو و بعد وارد شو.';

  @override
  String get loginSuccess => 'با موفقیت وارد شدی!';

  @override
  String get code => 'کد';

  @override
  String get codeHint => 'کد دسترسی خودت رو وارد کن';

  @override
  String get codeValidation => 'لطفاً کدت رو وارد کن';

  @override
  String get premiumLoginByCodeDescription =>
      'برای دسترسی به اشتراک‌های پریمیوم خودت، کد دسترسی‌ای رو که گرفتی وارد کن.';

  @override
  String get havingTrouble => 'مشکل داری؟';

  @override
  String get signedInAs => 'ایمیلی که با اون وارد شدی:';

  @override
  String signedInAsGuest(String account) {
    return 'الان با $account وارد شدی.';
  }

  @override
  String get guestAccount => 'حساب مهمان';

  @override
  String get premiumImportDescription =>
      'اگر به‌دلیل محدودیت‌های اینترنت، اشتراک‌های پریمیومت بارگیری نمیشن و با روش‌های موجود هم نمی‌تونی وصل بشی، می‌تونی فایلی رو که از مارکت‌پلیس گرفتی توی برنامه وارد کنی.';

  @override
  String accountPlanValidUntil(String date) {
    return 'تا $date اعتبار داره';
  }

  @override
  String accountPlanLocations(int count) {
    return '$count لوکیشن';
  }

  @override
  String get accountNoActivePlan => 'پلن فعالی پیدا نشد.';

  @override
  String get accountSeePlans => 'دیدن پلن‌ها';

  @override
  String get planningToExit => 'قصد خروج داری؟';

  @override
  String get signOut => 'خروج از حساب';

  @override
  String get signOutSuccess => 'با موفقیت از حسابت خارج شدی!';

  @override
  String get cancel => 'انصراف';

  @override
  String get deleteAccount => 'حذف حساب کاربری';

  @override
  String get deleteAccountConfirmation =>
      'حسابت برای همیشه حذف می‌شه و همراهش اشتراک پریمیوم فعال و موجودی کیف پولت هم از بین می‌ره. این کار قابل بازگشت نیست و ما هم نمی‌تونیم حسابت رو برگردونیم.';

  @override
  String get deleteAccountSuccess => 'حساب کاربری با موفقیت حذف شد.';

  @override
  String get deleteAccountFailed => 'حذف حساب کاربری ناموفق بود';

  @override
  String get deleteAccountTitle => 'حسابت حذف بشه؟';

  @override
  String deleteAccountTypeToConfirm(String word) {
    return 'برای تأیید، کلمه‌ی $word رو پایین بنویس.';
  }

  @override
  String get deleteAccountConfirmWord => 'حذف';

  @override
  String get signOutTitle => 'از حسابت خارج می‌شی؟';

  @override
  String get signOutConfirmation =>
      'برای استفاده دوباره از روش‌های اتصال پریمیوم روی این دستگاه، باید دوباره وارد حسابت بشی.';

  @override
  String get settingsMarketplace => 'پریمیوم';

  @override
  String get marketplaceDescription =>
      'دسترسی VPN پریمیوم با\nاتصال سریع و پایدار.';

  @override
  String get loggedIn => 'وارد شدین';

  @override
  String get loginOrRegister => 'ورود یا ثبت‌نام';

  @override
  String get premiumActive => 'پریمیوم فعاله';

  @override
  String get premiumFromFileNote =>
      'پریمیومت از یه فایل اومده. فقط اگه حساب خودته وارد شو.';

  @override
  String get loginByCode => 'ورود با کد';

  @override
  String get backToLoginByEmail => 'بازگشت به ورود با ایمیل';

  @override
  String get connectionRequired => 'اتصال لازم است';

  @override
  String get connectionRequiredDescription =>
      'برای اینکه ورود یا ثبت‌نام به‌صورت امن انجام بشه، اول باید با یکی از متدهای اتصال موجود وصل بشی.';

  @override
  String get speedTestFailed => 'تست سرعت ناموفق بود؛ لطفاً دوباره تلاش کن.';

  @override
  String get speedTestConnectionUnstable =>
      'اتصالت کند یا ناپایدار به نظر می‌رسه.';

  @override
  String speedTestMayUse(int megabytes) {
    return 'حداکثر حدود $megabytes مگابایت مصرف می‌کنه';
  }

  @override
  String speedTestUsed(int megabytes) {
    return 'این تست حدود $megabytes مگابایت مصرف کرد';
  }

  @override
  String get tvHoldOkToReorder => 'برای جابه‌جایی، دکمه OK رو نگه‌دار';

  @override
  String get tvMoveModeHint => 'با ▲ ▼ جابه‌جا کن· OK برای پایان';

  @override
  String get channelInviteTitle => 'بیا توی کانال تلگراممون';

  @override
  String get channelInviteMessage =>
      'خبر نسخه‌های جدید، وضعیت اینترنت و آموزش‌ها رو اونجا می‌ذاریم. کانال رسمی دیفیکسه، پس همیشه می‌دونی نسخه‌ی اصلی رو از کجا بگیری.';

  @override
  String get channelInviteOpen => 'باز کردن کانال';

  @override
  String get channelInviteDismiss => 'نه، ممنون';

  @override
  String get privateDnsTitle => 'DNS خصوصی روشنه';

  @override
  String privateDnsMessage(String host) {
    return 'گوشیت درخواست‌های DNS رو به $host می‌فرسته. اگر هنگام اتصال سایت‌ها باز نمیشن، در تنظیمات شبکه، DNS خصوصی رو روی «خودکار» یا «خاموش» بذار.';
  }

  @override
  String get privateDnsOpenSettings => 'باز کردن تنظیمات';

  @override
  String get privateDnsDismiss => 'بعداً';

  @override
  String get unofficialCopyTitle => 'این نسخه‌ی اصلی دیفیکس نیست';

  @override
  String get unofficialCopyMessage =>
      'این نسخه رو ما نساختیم و نمی‌دونیم چی توش عوض شده یا امنه یا نه. نسخه‌ی اصلی رایگانه.';

  @override
  String get unofficialCopyBlocked =>
      'این نسخه امن نیست، برای همین جلوی وصل شدنش رو گرفتیم. نسخه‌ی اصلی رایگانه.';

  @override
  String get unofficialCopyFromGithub => 'از گیت‌هاب:';

  @override
  String get unofficialCopyGithubSteps =>
      'الان فایل رو دانلود کن، بعد این نسخه رو پاک کن و فایل رو باز کن.';

  @override
  String get unofficialCopyFromPlay => 'از گوگل پلی:';

  @override
  String get unofficialCopyPlaySteps =>
      'اول این نسخه رو پاک کن، بعد دیفیکس رو نصب کن.';

  @override
  String get unofficialCopyDownload => 'دانلود از گیت‌هاب';

  @override
  String get unofficialCopyOpenPlay => 'باز کردن گوگل پلی';

  @override
  String get unofficialCopyLater => 'بعداً';

  @override
  String get unofficialCopyDismiss => 'بستن';

  @override
  String get marketplaceInfoDescription =>
      'این اشتراک پریمیوم مستقیماً از دیفیکس خریداری شده.';

  @override
  String get marketplaceInfoRemainingData => 'حجم باقی‌مانده';

  @override
  String get marketplaceInfoRemainingTime => 'زمان باقی‌مانده';

  @override
  String get marketplaceInfoGigabytes => 'گیگ';

  @override
  String get marketplaceInfoMegabytes => 'مگ';

  @override
  String get marketplaceInfoDays => 'روز';

  @override
  String get marketplaceInfoUsageError =>
      'دریافت میزان مصرف ممکن نشد؛ اتصالتون رو بررسی کرده و دوباره تلاش کنین.';

  @override
  String get marketplaceInfoRetry => 'تلاش دوباره';

  @override
  String get marketplaceInfoJumpDescription => 'تغییر سرور، بدون تغییر موقعیت.';

  @override
  String get marketplaceInfoJumpNoServer =>
      'فعلاً سرور دیگه‌ای توی این کشور نیست. یه کشور یا روش دیگه رو امتحان کن.';

  @override
  String get marketplaceInfoJump => 'پرش';

  @override
  String get marketplaceInfoJumpSuccess => 'سرور با موفقیت تغییر کرد.';

  @override
  String get marketplaceInfoJumpFailed => 'تغییر سرور ممکن نشد';

  @override
  String get jumpDisconnectTitle => 'VPN قطع میشه';

  @override
  String get jumpDisconnectMessage =>
      'با تغییر سرور، VPN قطع میشه. ادامه میدی؟';

  @override
  String get jumpDisconnectConfirm => 'بله، سرور رو تغییر بده';

  @override
  String get privacyNoticeTitle => 'اطلاعیه حریم خصوصی';

  @override
  String get privacyNoticeIntro => 'دیفیکس چه چیزهایی رو، به کجا می‌فرسته:';

  @override
  String get privacyNoticeConnection =>
      'هنگام باز شدن برنامه و هنگام اتصال، تنظیمات اتصال دریافت میشه و ارائه‌دهنده اینترنتت از روی نشانی IP شناسایی میشه؛ این کار از طریق سرورهای دیفیکس و سرویس‌های شناسایی IP مثل freeipapi.com و ip.sb انجام میشه. هنگام ورود به حساب پریمیوم، اطلاعات حسابت ارسال میشه.';

  @override
  String get privacyNoticeTelemetry =>
      'آمار استفاده و گزارش‌های خرابی به Google Firebase ارسال میشه. این داده‌ها اسم ارائه‌دهنده اینترنتت، متد اتصال و کشور خروجی VPN رو هم داره. اگه نخوای، می‌تونی «ارسال داده‌های عیب‌یابی» رو توی ترجیحات، بخش «حریم خصوصی»، خاموش کنی. توی ویندوز و لینوکس، دیفیکس گزارش‌های خرابی رو به سرویس Cloud Firestore می‌فرسته.';

  @override
  String get privacyNoticeTelemetryOptIn =>
      'فقط اگر پایین اجازه بدی: آمار استفاده و گزارش‌های خرابی به Google Firebase ارسال میشه. این داده‌ها اسم ارائه‌دهنده اینترنتت، متد اتصال و کشور خروجی VPN رو هم داره. توی ویندوز و لینوکس، دیفیکس گزارش‌های خرابی رو به سرویس Cloud Firestore می‌فرسته.';

  @override
  String get privacyNoticeShareDiagnostics =>
      'ارسال آمار استفاده و گزارش‌های خرابی';

  @override
  String get privacyNoticeChangeLater =>
      'هر وقت خواستی می‌تونی این انتخاب رو توی ترجیحات، بخش «حریم خصوصی»، عوض کنی.';

  @override
  String get privacyNoticeAds =>
      'تبلیغات از Google AdMob نمایش داده میشه که ممکنه برای شخصی‌سازیشون ازت رضایت بخواد.';

  @override
  String get privacyNoticeSpeedTest =>
      'هنگام اجرای تست سرعت، نتایجش به کلودفلر ارسال میشه.';

  @override
  String get privacyNoticeUsageCount =>
      'روزی یک بار، وقتی وصلی، برنامه یه شمارش ناشناس به سرورهای دیفیکس می‌فرسته: سیستم‌عامل و اینکه تلویزیونه یا نه، نسخه برنامه، جایی که برنامه رو ازش گرفتی، توی اندروید کلیدی که باهاش امضا شده و اینکه آمار استفاده رو ارسال می‌کنی یا نه. هیچ شناسه، حساب یا نشانی IP نگه داشته نمیشه؛ فقط می‌فهمیم چند نفر از دیفیکس استفاده می‌کنن و کدوم نسخه‌ها واقعاً مال خودمونن. نسخه‌ای که مال ما نباشه، اسم برنامه و اسم بسته‌ش رو هم می‌فرسته.';

  @override
  String get privacyNoticeOwnTraffic =>
      'هنگام اتصال VPN، برنامه اتصال‌های خودش رو هم از طریق اون می‌فرسته، به جز اتصال‌هایی که خود VPN رو برقرار می‌کنن.';

  @override
  String get privacyNoticeLocal =>
      'نام ارائه‌دهنده اینترنتت روی همین دستگاه نگه داشته میشه، تا اتصال‌های بعدی سریع‌تر برقرار بشن.';

  @override
  String get privacyNoticeVpnProfile =>
      'با ادامه، با نصب پروفایل VPN موافقت می‌کنی.';

  @override
  String get privacyNoticeGotIt => 'متوجه شدم';

  @override
  String get settingsShareDiagnostics => 'ارسال داده‌های عیب‌یابی';

  @override
  String get settingsShareDiagnosticsNote =>
      'آمار استفاده و گزارش‌های خرابی، همراه با اسم ارائه‌دهنده اینترنتت، متد اتصال و کشور خروجی VPN.';

  @override
  String get adTapToLearnMore => 'برای اطلاعات بیشتر ضربه بزن';

  @override
  String get adClickToLearnMore => 'برای اطلاعات بیشتر کلیک کن';

  @override
  String get premiumTitle => 'پریمیوم';

  @override
  String get premiumTabAccount => 'حساب کاربری';

  @override
  String get premiumTabPlans => 'پلن‌ها';

  @override
  String get premiumTabWallet => 'کیف پول';

  @override
  String get premiumTabSupport => 'پشتیبانی';

  @override
  String get selectPlanDuration =>
      'مدت‌زمان پلنی که میخوای خریداری کنی رو انتخاب کن:';

  @override
  String get premiumPlansLoadFailed =>
      'پلن‌ها لود نشدن. اینترنتت رو چک کن و دوباره امتحان کن.';

  @override
  String get premiumPlansRetry => 'دوباره امتحان کن';

  @override
  String creditsPrice(String price) {
    return '$price اعتبار';
  }

  @override
  String creditsPriceRange(String min, String max) {
    return '$min تا $max اعتبار';
  }

  @override
  String get premiumChooseDevices => 'چند تا دستگاه لازم داری؟';

  @override
  String premiumDeviceCount(int count) {
    return '$count دستگاه';
  }

  @override
  String premiumDataVolume(String gb) {
    return '$gb گیگ';
  }

  @override
  String get premiumUnlimitedData => 'نامحدود';

  @override
  String premiumDeviceOption(String devices, String volume) {
    return '$devices، $volume';
  }

  @override
  String get choose => 'انتخاب';

  @override
  String get payNow => 'پرداخت';

  @override
  String get whatYoullGet => 'چه چیزی دریافت می‌کنی';

  @override
  String get months => 'ماه';

  @override
  String get subscriptionSuccess => 'اشتراک پلن با موفقیت انجام شد!';

  @override
  String get selectTopUpAmount => 'لطفاً مبلغ شارژ کیف پول رو انتخاب کن:';

  @override
  String get paymentSuccessful => 'پرداخت موفق بود';

  @override
  String get walletToppedUp => 'کیف پولت شارژ شد';

  @override
  String get continueAction => 'ادامه';

  @override
  String get purchaseCredits => 'خرید اعتبار';

  @override
  String get back => 'بازگشت';

  @override
  String get selectAmount => 'لطفاً یک مبلغ انتخاب کن';

  @override
  String get balance => 'موجودی';

  @override
  String get topUp => 'شارژ';

  @override
  String get registerToAccessPremium =>
      'برای دسترسی به امکانات پریمیوم باید ثبت‌نام کنی.';

  @override
  String get continueWithApple => 'ادامه با Apple';

  @override
  String get goToLoginSection => 'رفتن به بخش ورود';

  @override
  String get easyLogin => 'ورود آسان';

  @override
  String get needHelp => 'به کمک نیاز داری؟';

  @override
  String get supportContactDescription =>
      'از طریق راه‌های ارتباطی زیر با تیم پشتیبانی ما در تماس باش:';

  @override
  String get telegram => 'تلگرام';

  @override
  String get website => 'وب‌سایت';

  @override
  String get settingsMethodsPremium => 'پریمیوم';

  @override
  String get settingsMethodsMarket => 'مارکت';

  @override
  String get settingsMethodsBuiltIn => 'پیشفرض';

  @override
  String get settingsMethodsRewards => 'جوایز';

  @override
  String settingsMethodsOnCount(int active, int total) {
    return '$active از $total';
  }

  @override
  String settingsMethodsBySeller(String seller) {
    return 'از $seller';
  }

  @override
  String settingsMethodsDaysLeft(int days) {
    return '$days روز مانده';
  }

  @override
  String get settingsMethodsExpired => 'منقضی شده';

  @override
  String get settingsMethodsSubscription => 'اشتراک';

  @override
  String get settingsMethodsBestFirst => 'مرتب شده بر اساس بهترین اتصال';

  @override
  String get settingsMethodsFastestFirst => 'مرتب شده بر اساس سرعت';

  @override
  String get premiumLandingHeadline => 'دسترسی به';

  @override
  String get premiumLandingSubheadline => 'امکانات بیشتر';

  @override
  String get premiumLandingDescription =>
      'به سرورهای اختصاصی، لوکیشن‌های دلخواه، تجربه‌ای بدون تبلیغات، جواب زودتر از دستیار هوشمند و پشتیبانی تیممون دسترسی ویژه داشته باش';

  @override
  String get premiumLandingDescriptionNoAssistant =>
      'به سرورهای اختصاصی، لوکیشن‌های دلخواه، تجربه‌ای بدون تبلیغات و پشتیبانی تیممون دسترسی ویژه داشته باش';

  @override
  String get premiumFeatureDedicatedServers => 'سرورهای اختصاصی';

  @override
  String get premiumFeatureAdFree => 'بدون تبلیغات';

  @override
  String get premiumFeatureChooseLocation => 'انتخاب لوکیشن';

  @override
  String get premiumFeatureHigherSpeeds => 'سرعت بالاتر';

  @override
  String get premiumFeatureFewerDrops => 'قطعی کمتر';

  @override
  String get premiumFeatureSeveralDevices => 'چند دستگاه هم‌زمان';

  @override
  String get premiumUnlockAccess => 'دریافت دسترسی';

  @override
  String get premiumLetsExplore => 'بزن بریم';

  @override
  String get premiumUserArea => 'پنل کاربری';

  @override
  String get premiumLandingHeadlineActive => 'دسترسی داری به';

  @override
  String get premiumLandingDescriptionActive =>
      'اشتراک پریمیومت فعاله. از سرورهای اختصاصی، لوکیشن‌های دلخواه، تجربه‌ی بدون تبلیغات و پشتیبانی دستیار هوشمند و تیممون لذت ببر';

  @override
  String get premiumLandingDescriptionActiveNoAssistant =>
      'اشتراک پریمیومت فعاله. از سرورهای اختصاصی، لوکیشن‌های دلخواه، تجربه‌ی بدون تبلیغات و پشتیبانی تیممون لذت ببر';

  @override
  String get nextConfigAction => 'بعدی';

  @override
  String nextConfig(String action) {
    return 'کانفیگ $action';
  }

  @override
  String get configNavOr => 'یا';

  @override
  String get configNavGroup => 'گروه';

  @override
  String get configNavPrevious => 'قبلی';

  @override
  String get configNavNextConfig => 'کانفیگ بعدی';

  @override
  String get configNavPreviousConfig => 'کانفیگ قبلی';

  @override
  String get configNavNextGroup => 'گروه بعدی';

  @override
  String get configNavPreviousGroup => 'گروه قبلی';

  @override
  String get assistantTitle => 'دستیار دیفیکس';

  @override
  String get assistantGreeting =>
      'مشکلت رو تو یه پیام کامل بنویس: چی شده، چی امتحان کردی و از کدوم روش اتصال استفاده می‌کنی. یه پیام کامل یعنی جواب بهتر و سریع‌تر.';

  @override
  String get assistantInputHint => 'کل سؤالت رو تو یه پیام بنویس…';

  @override
  String get assistantSend => 'ارسال';

  @override
  String get assistantTyping => 'داره می‌نویسه…';

  @override
  String get assistantHeld =>
      'این مورد رو باید یکی از همکارای تیم پشتیبانی بررسی کنه. تیکت باز کن تا همین‌جا جوابت رو بدن.';

  @override
  String get assistantForwarded =>
      'پیامت رو برای تیم پشتیبانی فرستادیم. ممکنه جوابشون یه کم طول بکشه. بعداً همین‌جا سر بزن.';

  @override
  String get assistantBusy =>
      'الان سرم شلوغه. یه دقیقه دیگه دوباره امتحان کن، یا تیکت باز کن.';

  @override
  String get assistantFailed =>
      'الان نتونستم جواب بدم. بعداً دوباره امتحان کن، یا تیکت باز کن.';

  @override
  String get assistantSolved => 'حل شد';

  @override
  String get assistantNotSolved => 'حل نشد، تیکت باز کن';

  @override
  String get assistantOpenTicket => 'باز کردن تیکت';

  @override
  String get assistantThanks => 'خوشحالم که کمک کرد!';

  @override
  String assistantTicketOpened(int id, String title) {
    return 'تیکت #$id باز شد: $title';
  }

  @override
  String assistantTicketClosed(int id) {
    return 'تیکت #$id بسته شد.';
  }

  @override
  String get assistantTicketBanner =>
      'تیکتت دست تیم پشتیبانیه. پیام‌هایی که الان می‌فرستی به اون‌ها می‌رسه و جوابشون همین‌جا نشون داده می‌شه.';

  @override
  String get assistantSupportTeam => 'تیم پشتیبانی';

  @override
  String get assistantPreparing => 'در حال آماده کردن گفتگو…';

  @override
  String get assistantStartFailed =>
      'گفتگو شروع نشد. اتصالت رو چک کن و دوباره امتحان کن.';

  @override
  String get assistantRetry => 'دوباره امتحان کن';

  @override
  String get assistantOff =>
      'گفتگو الان در دسترس نیست. هنوز می‌تونی با فرم تیکت بهمون پیام بدی.';

  @override
  String get assistantOpenForm => 'باز کردن فرم تیکت';

  @override
  String get assistantSendFailed => 'پیامت ارسال نشد. دوباره امتحان کن.';

  @override
  String get assistantTooMany =>
      'این ساعت زیاد سؤال پرسیدی. یه کم صبر کن، یا تیکت باز کن.';

  @override
  String get assistantName => 'دیفیکس';

  @override
  String get assistantHint => 'کمک لازم داری؟';

  @override
  String get assistantAiNotice =>
      'مسئولیت جواب‌های هوش مصنوعی با ما نیست و ممکنه تیم پشتیبانی گفتگوت رو بخونه. رمز یا لینک کانفیگ نفرست. اطلاعات شخصیت رو پاک می‌کنیم، گفتگوها رو برای آموزش بی‌نام می‌کنیم و بعد از ۹۰ روز پاکشون می‌کنیم.';

  @override
  String get assistantGetPremium => 'پریمیوم بگیر';

  @override
  String get assistantNotSolvedPremium => 'حل نشد، پریمیوم بگیر';

  @override
  String get assistantHeldFree =>
      'این مورد رو باید یکی از همکارای تیم پشتیبانی بررسی کنه. با پریمیوم می‌تونی تیکت باز کنی تا همین‌جا جوابت رو بدن.';

  @override
  String get assistantBusyFree =>
      'الان خیلیا دارن سؤال می‌پرسن. یه دقیقه دیگه دوباره امتحان کن. سؤالای کاربرای پریمیوم زودتر جواب می‌گیرن.';

  @override
  String get assistantFailedFree =>
      'الان نتونستم جواب بدم. بعداً دوباره امتحان کن.';

  @override
  String get assistantTooManyFree => 'این ساعت زیاد سؤال پرسیدی. یه کم صبر کن.';

  @override
  String get assistantOffFree =>
      'گفتگو الان در دسترس نیست. بعداً دوباره امتحان کن. با پریمیوم می‌تونی با فرم تیکت بهمون پیام بدی.';

  @override
  String get assistantTicketPremium => 'تیکت فقط برای کاربرای پریمیومه.';

  @override
  String get navVpn => 'VPN';

  @override
  String get stories => 'استوری‌ها';

  @override
  String get storyReadMore => 'بیشتر بخون';

  @override
  String get storyHoldToPause => 'نگه دار تا وایسه';

  @override
  String get storyLike => 'دوستش دارم';

  @override
  String get storyMute => 'دیگه استوری‌های مشابه رو نشونم نده';

  @override
  String get storyMuteQuestion => 'دیگه استوری‌های مشابه رو نشونت ندیم؟';

  @override
  String get storyMuteYes => 'آره!';

  @override
  String get storyMuteCancel => 'بی‌خیال';

  @override
  String storyMuteTopicQuestion(String topic) {
    return 'دیگه استوری‌های موضوع «$topic» رو نشونت ندیم؟';
  }

  @override
  String get setupWizardTitle => 'شروع کنیم';

  @override
  String get setupWizardIntro =>
      'اولین باره که دیفیکس رو باز کردی؛ این چند مرحله قدم به قدم همه‌چی رو برات آماده می‌کنه.';

  @override
  String setupWizardStepLabel(int number) {
    return 'مرحله $number';
  }

  @override
  String get setupWizardStepProfile => 'ساختن پروفایل';

  @override
  String get setupWizardStepFlowline => 'گرفتن فلولاین';

  @override
  String get setupWizardStepConfiguration => 'به‌روز کردن تنظیمات';

  @override
  String get notificationOpenLink => 'بازش کن';

  @override
  String get insightsTitle => 'آمار من';

  @override
  String get insightsHeadlineIs => '';

  @override
  String get insightsHeadlineTrust => 'رفیق مطمئنته';

  @override
  String get insightsCheckConnected => 'به VPN وصلی';

  @override
  String get insightsCheckLocation => 'موقعیتت مخفیه';

  @override
  String get insightsCheckSameCountry => 'سرور توی کشور خودته';

  @override
  String get insightsCheckDnsActive => 'DNS فعاله';

  @override
  String get insightsCheckNoDnsLeaks => 'DNS نشت نمی‌کنه';

  @override
  String get insightsCheckIpHidden => 'IPت مخفیه';

  @override
  String get insightsCheckPassed => 'اوکیه';

  @override
  String get insightsCheckFailed => 'محافظت نمی‌شه';

  @override
  String get insightsCheckUnknown => 'هنوز چک نشده';

  @override
  String get insightsCheckMeasuring => 'داره چک می‌شه';

  @override
  String insightsActivityDays(int days) {
    return 'فعالیت $days روز گذشته';
  }

  @override
  String get insightsDataUse => 'مصرف اینترنت';

  @override
  String get insightsDataUseApps => 'برنامه‌هات';

  @override
  String get insightsDataUseOwn => 'خود دیفیکس';

  @override
  String insightsDataUseAtLeast(String amount) {
    return 'حداقل $amount';
  }

  @override
  String insightsDataUseInfo(int days) {
    return 'حجمی که برنامه‌هات توی $days روز گذشته از طریق دیفیکس دریافت و ارسال کردن. خود دیفیکس هم برای پیدا کردن اتصال و نگه داشتنش حجم مصرف می‌کنه. همه‌ش رو نمی‌تونه بشمره، واسه همین می‌گه «حداقل».';
  }

  @override
  String get insightsLiveData => 'مصرف زنده';

  @override
  String insightsLiveDataInfo(int seconds) {
    return 'اینکه برنامه‌هات توی $seconds ثانیه گذشته چقدر از طریق دیفیکس آپلود و دانلود کردن. تا وقتی وصلی، هر چند ثانیه به‌روز می‌شه.';
  }

  @override
  String get insightsWeeklyUsage => 'مصرف هفتگی';

  @override
  String insightsWeeklyUsageInfo(int days) {
    return 'اینکه برنامه‌هات توی هر کدوم از $days روز گذشته چقدر از طریق دیفیکس آپلود و دانلود کردن. روی هر روز بزن تا جمعش رو ببینی.';
  }

  @override
  String get insightsPremiumOnly => 'فقط پریمیوم';

  @override
  String get insightsTopProtocols => 'پروتکل‌های برتر';

  @override
  String get insightsTopLocations => 'لوکیشن‌های برتر';

  @override
  String get insightsOther => 'بقیه';

  @override
  String insightsDuration(int hours, int minutes) {
    return '$hours ساعت و $minutes دقیقه';
  }

  @override
  String insightsMinutes(int minutes) {
    return '$minutes دقیقه';
  }

  @override
  String get insightsNoActivity => 'هنوز چیزی نیست. وصل شو تا اینجا ببینیش.';

  @override
  String get insightsPrivacyNote =>
      'فقط ۱۴ روز روی همین دستگاه می‌مونه و هیچ‌جا فرستاده نمی‌شه.';

  @override
  String get insightsClearHistory => 'پاک کردن تاریخچه';

  @override
  String get insightsClearConfirm =>
      'تاریخچه‌ی دیفیکس رو از این دستگاه پاک کنیم؟ دیگه برنمی‌گرده.';

  @override
  String get insightsClearYes => 'پاک کن';

  @override
  String get insightsSecure => 'اتصالت امنه';

  @override
  String get insightsNotSecure => 'اتصالت امن نیست';

  @override
  String get insightsTapToConnect => 'بزن تا وصل شی';

  @override
  String get insightsShieldTitle => 'سپرت';

  @override
  String get insightsShieldInfo =>
      'وقتی وصلی و هیچ چکی رد نشده باشه، سبز می‌شه؛ وقتی وصل نیستی یا یه چک رد بشه، نارنجی می‌شه. روی هر چک بزن تا ببینی یعنی چی.';

  @override
  String get insightsCheckInfoConnected =>
      'ترافیکت از تونل رمزنگاری‌شده‌ی دیفیکس رد می‌شه، پس شبکه‌ت نمی‌تونه بخونه‌ش یا دستکاریش کنه.';

  @override
  String get insightsCheckInfoDnsActive =>
      'اسم سایت‌ها از توی تونل پیدا می‌شن، نه از طرف اینترنتت، پس نمی‌فهمه کدوم سایت‌ها رو باز می‌کنی.';

  @override
  String get insightsCheckInfoNoDnsLeaks =>
      'چک می‌کنه هیچ درخواستی برای پیدا کردن سایت‌ها از کنار تونل به اینترنت‌دهنده‌ت نرسه. وقتی وصلی، دیفیکس اینو با سرویس خودش تست می‌کنه؛ تا تست انجام نشده، تیک نمی‌خوره.';

  @override
  String get insightsCheckInfoLocation =>
      'سایت‌ها یه کشور دیگه می‌بینن، نه کشوری که توشی.';

  @override
  String get insightsCheckInfoSameCountry =>
      'سرور VPN توی کشور خودته. سایت‌ها آدرس اونو می‌بینن، نه آدرس خودت رو، ولی هنوز همون کشور رو می‌بینن. با یه سرور توی کشور دیگه، اینم مخفی می‌شه.';

  @override
  String get insightsCheckInfoIpHidden =>
      'سایت‌ها آدرس VPN رو می‌بینن، نه آدرس خودت رو.';

  @override
  String insightsCheckNow(String state) {
    return 'الان: $state';
  }

  @override
  String insightsActivityInfo(int days) {
    return 'اینکه توی هر کدوم از $days روز گذشته دیفیکس چقدر ازت محافظت کرده. روی هر ستون بزن تا اون روز رو ببینی.';
  }

  @override
  String get insightsTopProtocolsInfo =>
      'روش‌های اتصالی که بیشتر از همه ازت محافظت کردن. دیفیکس خودش بهترین روش رو برای شبکه‌ت انتخاب می‌کنه.';

  @override
  String get insightsTopLocationsInfo =>
      'کشورهایی که ترافیکت ازشون بیرون رفته، از بیشترین به کمترین.';

  @override
  String insightsAboutPart(String part) {
    return 'درباره‌ی $part';
  }

  @override
  String get insightsPremiumFreeNow => 'قابلیت پریمیوم، فعلاً رایگان';

  @override
  String get premiumFeatureInsights => 'آمار اتصال';

  @override
  String get premiumFeatureFreeNow => 'فعلاً رایگان';

  @override
  String get assistantPremiumOnly =>
      'دستیار دیفیکس جزو پریمیومه: جواب سریع از هوش مصنوعی‌مون، و هر وقت لازم شد تیکت به تیم پشتیبانی.';

  @override
  String get assistantShareDetails => 'اطلاعات حساب و دستگاه رو بفرست';

  @override
  String get assistantShareDetailsNote =>
      'وقتی از دستیار سؤال می‌پرسی، موجودی، سفارش‌ها، پرداخت‌ها، تیکت‌ها و مشخصات دستگاهت رو می‌بینه.';

  @override
  String get assistantHelpImprove => 'به بهتر شدن هوش مصنوعی کمک کن';

  @override
  String get assistantHelpImproveNote =>
      'گفتگوهای بی‌نام‌شده کمکمون می‌کنن دستیار رو بهتر کنیم.';

  @override
  String get settingsAssistantSection => 'دستیار';

  @override
  String get assistantAiShortNotice => 'جواب‌های هوش مصنوعی ممکنه اشتباه باشن!';

  @override
  String get assistantMoreDetails => 'جزئیات بیشتر';

  @override
  String get assistantTicketTitle => 'تیکت باز کنیم؟';

  @override
  String get assistantTicketBody =>
      'تیم پشتیبانی این گفتگو رو می‌خونه و همین‌جا جوابت رو می‌ده.';

  @override
  String get assistantTicketSettings =>
      'تنظیمات اپت هم همراهش می‌ره تا سریع‌تر کمکت کنیم. اسم اپ‌ها و سایت‌هایی که انتخاب کردی نمیاد، فقط تعدادشون.';

  @override
  String get assistantAttachLogs =>
      'لاگ‌های اپ رو هم بفرست (آی‌پی، سرورها و کلیدها پاک می‌شن)';

  @override
  String get assistantTicketConfirm => 'باز کن';

  @override
  String get premiumFeatureAiAssistant => 'دستیار هوشمند با اولویت';

  @override
  String get premiumFeatureSupportTickets => 'تیکت پشتیبانی';

  @override
  String get assistantTeaserExample => 'نمونه';

  @override
  String get assistantTeaserQuestion =>
      'وی‌پی‌ان وصل می‌شه ولی هیچ سایتی باز نمی‌شه.';

  @override
  String get assistantTeaserAnswer =>
      'از تنظیمات یه روش اتصال دیگه رو امتحان کن و دوباره وصل شو. اگه باز درست نشد، تیم پشتیبانی بررسیش می‌کنه.';

  @override
  String get insightsTitleConnectedPassed => 'به VPN وصلی';

  @override
  String get insightsTitleConnectedFailed => 'به VPN وصل نیستی';

  @override
  String get insightsTitleDnsActivePassed => 'DNS فعاله';

  @override
  String get insightsTitleDnsActiveFailed => 'DNS غیرفعاله';

  @override
  String get insightsTitleNoDnsLeaksPassed => 'DNS نشت نمی‌کنه';

  @override
  String get insightsTitleNoDnsLeaksFailed => 'DNS داره نشت می‌کنه';

  @override
  String get insightsTitleLocationPassed => 'موقعیتت مخفیه';

  @override
  String get insightsTitleLocationFailed => 'موقعیتت معلومه';

  @override
  String get insightsTitleIpHiddenPassed => 'IPت مخفیه';

  @override
  String get insightsTitleIpHiddenFailed => 'IPت معلومه';

  @override
  String get confirm => 'تأیید';

  @override
  String assistantInLine(int position, num minutes) {
    final intl.NumberFormat minutesNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'الان سؤال زیاده. نفر $position صفی، حدود $minutesString دقیقه دیگه نوبتت می‌شه. می‌تونی چت رو ببندی؛ جوابت همین‌جا می‌مونه.';
  }

  @override
  String get assistantInLineFree =>
      'سؤالای کاربرای پریمیوم زودتر جواب می‌گیرن.';

  @override
  String get networkStatusCut => 'اینترنت خارج الان قطعه، مشکل از گوشیت نیست';

  @override
  String get networkStatusOffline =>
      'اینترنتت وصل نیست، وای‌فای یا دیتات رو چک کن';

  @override
  String failedTryDeepScan(String deepScan) {
    return 'اینترنتت ضعیفه؟ «$deepScan» رو توی ترجیحات روشن کن و دوباره وصل شو';
  }

  @override
  String failedBuiltInOff(String reset) {
    return 'متدهای پیشفرض خاموشن. توی ترجیحات «$reset» رو بزن تا روشن بشن';
  }

  @override
  String get configFeedbackQuestion => 'کیفیت اتصالت چطور بود؟';

  @override
  String get configFeedbackLike => 'خوبه';

  @override
  String get configFeedbackDislike => 'خوب نیست';

  @override
  String get settingsQualityChecks => 'بررسی خودکار';

  @override
  String get settingsQualityChecksNote =>
      'یه کم حجم اضافه مصرف می‌کنه تا زودتر بفهمه اتصالت کند شده یا از کار افتاده، و کانفیگ بعدی رو بهت پیشنهاد بده. روزی حداکثر چند مگابایت. روی دیتای موبایل خودش خاموش می‌شه.';

  @override
  String get settingsConfigFeedback => 'بازخورد اتصال';

  @override
  String get settingsConfigFeedbackNote =>
      'کمی بعد از وصل شدن می‌پرسه کیفیت اتصالت چطوره.';

  @override
  String get slowConnectionOffer =>
      'اتصالت کنده. کانفیگ بعدی رو امتحان کن، شاید سریع‌تر باشه.';

  @override
  String get failingConnectionOffer =>
      'وصلی، ولی برنامه‌هات جوابی نمی‌گیرن. کانفیگ بعدی رو امتحان کن.';

  @override
  String get deadConnectionOffer =>
      'اتصالت از کار افتاده. کانفیگ بعدی رو امتحان کن.';

  @override
  String get slowConnectionAgain =>
      'اتصالت کنده. دوباره وصل شو، شاید بهتر بشه.';

  @override
  String get failingConnectionAgain =>
      'وصلی، ولی برنامه‌هات جوابی نمی‌گیرن. دوباره وصل شو، شاید درست بشه.';

  @override
  String get deadConnectionAgain => 'اتصالت از کار افتاده. دوباره وصل شو.';

  @override
  String get slowConnectionNext => 'کانفیگ بعدی';

  @override
  String get connectAgain => 'دوباره وصل شو';

  @override
  String get slowConnectionNotNow => 'الان نه';

  @override
  String vpnNoticeConnected(String method) {
    return 'با $method وصلی';
  }

  @override
  String get vpnNoticeFailed => 'اتصال برقرار نشد';

  @override
  String get vpnNoticeNothingConnected =>
      'هیچ کانفیگی وصل نشد. دیفیکس رو باز کن و دوباره امتحان کن.';

  @override
  String get vpnNoticeAlerts => 'مشکلات اتصال';

  @override
  String get supportFormGreeting =>
      'همه‌چیز رو توی یه پیام بنویس، «ارسال» رو بزن و منتظر جواب بمون. لازم نیست دوباره پیام بدی.';

  @override
  String get supportFormSteps => 'چطوری کار می‌کنه';

  @override
  String get supportFormStepWrite => 'همه‌چیز رو بنویس';

  @override
  String get supportFormStepSend => '«ارسال» رو بزن';

  @override
  String get supportFormStepWait => 'منتظر جواب بمون';

  @override
  String get supportFormStepWaitSupport => 'منتظر جواب پشتیبانی بمون';

  @override
  String get supportFormTopic => 'موضوع چیه؟';

  @override
  String get supportFormSkip => 'رد شو';

  @override
  String get supportFormHints => 'اینا کمک می‌کنه:';

  @override
  String get supportFormHintWhat => 'چی شده و از کی؟';

  @override
  String get supportFormHintError => 'متن دقیق خطا، اگه خطایی می‌بینی';

  @override
  String get supportFormHintTried => 'تا حالا چه کارهایی کردی؟';

  @override
  String get supportFormMessage => 'همه‌چیز رو اینجا بنویس…';

  @override
  String get supportFormNotSent =>
      'هنوز ارسال نشده. اگه چیزی جا مونده اضافه کن، بعد «ارسال» رو بزن.';

  @override
  String get supportFormTooShort => 'یه کم بیشتر بنویس: چی شده و از کی؟';

  @override
  String get supportFormQuestionSent =>
      '✅ سؤالت ارسال شد. جواب همین‌جا میاد و لازم نیست دوباره پیام بدی.';

  @override
  String get supportFormFollowUp =>
      'چیزی مونده؟ توی یه پیام بنویس، بعد «ارسال» رو بزن.';

  @override
  String get supportFormNewQuestion => 'سؤال جدید';

  @override
  String get supportFormForgot => 'یه چیزی جا موند';

  @override
  String get supportFormForgotPrompt =>
      'چی جا موند؟ توی یه پیام بنویس، بعد «ارسال» رو بزن. فقط یه بار می‌تونی این کار رو بکنی.';

  @override
  String supportFormWaiting(int id) {
    return 'تیکت #$id دست پشتیبانیه. لطفاً منتظر جواب بمون. جواب همین‌جا میاد و لازم نیست دوباره پیام بدی.';
  }

  @override
  String supportFormAnswered(int id) {
    return 'پشتیبانی جواب تیکت #$id رو داد.';
  }

  @override
  String get supportFormReplyPrompt =>
      'هنوز کمک می‌خوای؟ همه‌چیز رو توی یه پیام بنویس، بعد «ارسال» رو بزن و منتظر جواب پشتیبانی بمون.';

  @override
  String get supportFormHeldBack =>
      'این ارسال نشد. تیکتت دست پشتیبانیه، لطفاً منتظر جواب بمون.';

  @override
  String get supportFormClosed =>
      'اون تیکت بسته شده. اگه هنوز کمک می‌خوای، یه سؤال جدید بپرس.';

  @override
  String get supportFormTicketBody =>
      'سؤالت همون‌طور که نوشتی می‌ره برای تیم پشتیبانی. بعدش همین‌جا منتظر جوابشون بمون؛ لازم نیست دوباره پیام بدی.';

  @override
  String get supportFormTicketSend => 'ارسال تیکت';

  @override
  String get crashLogs => 'لاگ کرش‌ها';

  @override
  String get crashLogsNote =>
      'کرش‌های دفعه‌های قبل، که فقط روی همین دستگاه می‌مونن. برای فرستادن به پشتیبانی کپیشون کن.';

  @override
  String get crashLogsEmpty => 'هنوز هیچ کرشی روی این دستگاه ثبت نشده.';

  @override
  String get crashLogsCopied => 'لاگ کرش‌ها کپی شد';

  @override
  String get crashLogCore => 'کرش هسته';

  @override
  String get crashLogTunnel => 'کرش تونل';

  @override
  String get crashLogRecovered => 'خطای هسته، برنامه بسته نشد';

  @override
  String get spokenDisconnecting => 'درحال قطع اتصال';

  @override
  String get spokenCoreDown => 'وی‌پی‌ان کار نمی‌کنه';

  @override
  String get spokenStopConnecting => 'توقف اتصال';

  @override
  String spokenConfigStep(int step, int total) {
    return 'کانفیگ $step از $total';
  }

  @override
  String spokenConfigStepOnly(int step) {
    return 'کانفیگ $step';
  }

  @override
  String spokenConnectedFor(int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ساعت و ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes دقیقه',
    );
    return '$_temp0$_temp1 است که وصلی';
  }

  @override
  String spokenLocation(String country) {
    return 'موقعیت: $country';
  }

  @override
  String spokenPing(String ms) {
    return 'پینگ: $ms میلی‌ثانیه';
  }

  @override
  String get spokenPingMeasuring => 'درحال اندازه‌گیری پینگ';

  @override
  String get spokenPingAgain => 'دوباره اندازه می‌گیره';

  @override
  String get spokenStartSpeedTest => 'شروع تست سرعت';

  @override
  String get spokenStopSpeedTest => 'تست سرعت رو متوقف می‌کنه';

  @override
  String get spokenRefresh => 'تازه‌سازی';

  @override
  String get spokenAdd => 'افزودن';

  @override
  String spokenRemove(String name) {
    return 'حذف $name';
  }

  @override
  String get spokenShowPassword => 'نمایش رمز عبور';

  @override
  String get spokenHidePassword => 'پنهان کردن رمز عبور';

  @override
  String get spokenNextStory => 'استوری بعدی';

  @override
  String get spokenPreviousStory => 'استوری قبلی';

  @override
  String get spokenAd => 'تبلیغ';

  @override
  String get spokenCopies => 'کپیش می‌کنه';

  @override
  String get spokenCopied => 'کپی شد';
}
