// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Defyx VPN';

  @override
  String get headerTitleFirst => 'D';

  @override
  String get headerTitleRest => 'efyx';

  @override
  String get splashSubtitle => '为安全的互联网访问而设计，\n为所有人，在任何地方';

  @override
  String get connect => '连接';

  @override
  String get disconnect => '断开连接';

  @override
  String get connected => '已连接';

  @override
  String get disconnected => '已断开';

  @override
  String get connecting => '正在连接';

  @override
  String connectingVia(String groupName) {
    return '正在通过 $groupName 连接';
  }

  @override
  String get switchingMethod => '正在切换方式';

  @override
  String get speedTest => '速度测试';

  @override
  String get download => '下载';

  @override
  String get upload => '上传';

  @override
  String get ping => 'Ping';

  @override
  String get latency => '延迟';

  @override
  String get jitter => '抖动';

  @override
  String get packetLoss => '丢包';

  @override
  String get tapHere => '点击这里';

  @override
  String get settings => '设置';

  @override
  String get introduction => '介绍';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get termsAndConditions => '条款和条件';

  @override
  String get ourWebsite => '我们的网站';

  @override
  String get marketplace => '商店';

  @override
  String get support => '客服支持';

  @override
  String get telegramBot => 'Telegram 机器人';

  @override
  String get sourceCode => '源代码';

  @override
  String get openSourceLicenses => '开源许可证';

  @override
  String get betaCommunity => '测试社区';

  @override
  String get close => '关闭';

  @override
  String get copyLogs => '复制日志';

  @override
  String get logsCopied => '日志已复制到剪贴板';

  @override
  String get appLogs => '日志';

  @override
  String get appLogsEmpty => '暂无日志。';

  @override
  String get autoRefresh => '自动刷新';

  @override
  String get clear => '清除';

  @override
  String get quickMenu => '快速菜单';

  @override
  String get noInternet => '无网络连接';

  @override
  String get error => '错误';

  @override
  String get loading => '加载中';

  @override
  String get analyzing => '分析中';

  @override
  String get mbps => 'Mbps';

  @override
  String get ms => '毫秒';

  @override
  String get language => '语言';

  @override
  String get tips => '提示';

  @override
  String get english => 'English (英语)';

  @override
  String get chinese => '中文';

  @override
  String get persian => '波斯语';

  @override
  String get russian => '俄语';

  @override
  String get gotIt => '知道了';

  @override
  String get learnMore => '了解更多';

  @override
  String get defyxGoal => 'Defyx 的目标是确保安全地获取公共信息，并提供自由的浏览体验。';

  @override
  String get statusIsChilling => '正在休息。';

  @override
  String get statusIs => '';

  @override
  String get statusFailed => '失败了。';

  @override
  String get statusHas => '';

  @override
  String get statusIsReturning => '正在返回';

  @override
  String get statusToStandbyMode => '待机模式。';

  @override
  String get statusPluggingIn => '连接中 ...';

  @override
  String get statusPoweredUp => '已启动';

  @override
  String get statusDoingScience => '正在工作 ...';

  @override
  String get statusExitedMatrix => '已退出矩阵';

  @override
  String get statusSorry => '我们很抱歉 :(';

  @override
  String get statusConnectAlready => '立即连接';

  @override
  String get statusTestingSpeed => '正在测速 ...';

  @override
  String get statusIsReady => '已准备好';

  @override
  String get statusIsInTrouble => '遇到麻烦了。';

  @override
  String get statusDXcoreDown => 'DXcore 出故障了。';

  @override
  String get statusToSpeedTest => '进行速度测试';

  @override
  String get statusYoursToShape => '任您定制';

  @override
  String get settingsConnectionMethod => '连接方式';

  @override
  String get settingsEscapeMode => '流量控制';

  @override
  String get settingsDestination => '目的地';

  @override
  String get settingsSplitTunnel => '分流隧道';

  @override
  String get settingsKillSwitch => '紧急断网开关';

  @override
  String get settingsDeepScan => '深度扫描';

  @override
  String get settingsIncluded => '仅限所选';

  @override
  String get splitTunnelPreferences => '偏好设置';

  @override
  String get splitTunnelModeOff => '关闭';

  @override
  String get splitTunnelModeExclude => '排除所选';

  @override
  String get splitTunnelModeOnly => '仅限所选';

  @override
  String get splitTunnelReconnectNote => '分流设置的更改将在连接或重新连接后生效。';

  @override
  String get splitTunnelTabAddresses => '地址';

  @override
  String get splitTunnelTabApps => '应用';

  @override
  String get pressBackAgainToExit => '再按一次返回键退出';

  @override
  String get splitTunnelSearch => '搜索';

  @override
  String get splitTunnelOptions => '选项';

  @override
  String get splitTunnelImportApps => '导入';

  @override
  String get splitTunnelExportApps => '导出';

  @override
  String get splitTunnelAppsCopied => '设置已复制';

  @override
  String get splitTunnelAppsImported => '设置已导入';

  @override
  String get splitTunnelAppsClipboardEmpty => '剪贴板没有列表';

  @override
  String get splitTunnelAppsClipboardFailed => '剪贴板不可用';

  @override
  String get splitTunnelAppsParseFailed => '无法导入此列表';

  @override
  String get splitTunnelAddressHint => '在此输入 ...';

  @override
  String get splitTunnelInvalidDomain => '请输入有效的域名，例如 example.com';

  @override
  String get splitTunnelInvalidGeoip =>
      '请输入国家代码、IP 地址或 CIDR 范围，例如 ir、8.8.8.8 或 10.0.0.0/8';

  @override
  String get splitTunnelAppHint => '输入或选择路径 ...';

  @override
  String get splitTunnelBrowseFile => '选择文件';

  @override
  String get splitTunnelBrowseFolder => '选择文件夹';

  @override
  String get splitTunnelNoApps => '未找到应用';

  @override
  String get splitTunnelTabCountry => '国家';

  @override
  String get splitTunnelGeoSitesEmpty => '未找到国家';

  @override
  String get splitTunnelGeoSitesLoadFailed => '无法加载国家列表。请检查网络后重试。';

  @override
  String get splitTunnelGeoSitesRetry => '重试';

  @override
  String get settingsExcluded => '排除所选';

  @override
  String get settingsAtLeastOneCoreRequired => '至少需要启用一种连接方式';

  @override
  String get settingsResetToDefault => '重置';

  @override
  String get settingsAppGroup => '应用';

  @override
  String get settingsHealthChecks => '连接检查';

  @override
  String get settingsPrivacy => '隐私';

  @override
  String get settingsAutoDetect => '自动检测';

  @override
  String get settingsHapticFeedback => '触感反馈';

  @override
  String get offlineFlowlineMessage => '由于当前使用离线版本，Flowline更新已暂停。';

  @override
  String get offlineFlowlineUndo => '撤销';

  @override
  String get updateAvailable => '可用更新';

  @override
  String get updateRequired => '需要更新';

  @override
  String get updateOptionalMessage => '为了充分利用应用程序并享受最新改进，请更新到最新版本。';

  @override
  String get updateRequiredMessage =>
      '要继续使用 Defyx，请更新到最新版本。此更新包含关键改进，对应用功能必不可少。';

  @override
  String updateDownloadSize(String size) {
    return '下载大小：$size MB';
  }

  @override
  String get updateDownloading => '正在下载更新，准备好后会通知你。';

  @override
  String updateDownloadProgress(int percent) {
    return '正在下载… $percent%';
  }

  @override
  String get updateReadyToInstall => '更新已下载。重启 Defyx 即可安装。';

  @override
  String get updateRestart => '重启';

  @override
  String get updateNow => '立即更新';

  @override
  String get notNow => '暂不更新';

  @override
  String get updateMethods => '更新方法';

  @override
  String get importConfig => '导入配置';

  @override
  String get configImportDone => '您的配置已添加到列表。';

  @override
  String get configImportEmpty => '此文件中没有可用的配置，只有内置方法。';

  @override
  String get configImportFailed => '无法打开此文件。请重新下载后再试。';

  @override
  String get importedConfigsNotice => '您从文件导入了配置。使用时，其所有者会在设备列表中看到此设备。';

  @override
  String get importedConfigsRemove => '删除';

  @override
  String get importedConfigsDeviceLimit => '此套餐使用的设备数已达上限，因此其配置已从您的列表中移除。';

  @override
  String get importedConfigsDeviceRemoved => '这些配置的所有者移除了您的设备，因此它们已从您的列表中移除。';

  @override
  String get importedConfigsRemoveQuestion => '要删除导入的配置吗？再次使用时需要该文件。';

  @override
  String get synchronization => '同步';

  @override
  String get settingsDonation => '捐赠';

  @override
  String get settingsDonationDescription => '帮助我们打破数字审查和互联网过滤的壁垒。';

  @override
  String get settingsTrainingCenter => '培训中心';

  @override
  String get settingsTrainingCenterDescription =>
      '通过我们的 YouTube 教程学习如何使用 DefyxVPN。';

  @override
  String get authenticationRequired => '需要身份验证';

  @override
  String get premiumLoginDescription => '要访问您的高级订阅，您需要通过 Defyx 网站登录或创建账户。';

  @override
  String get email => '电子邮件';

  @override
  String get emailHint => 'example@domain.com';

  @override
  String get emailValidation => '请输入您的电子邮件';

  @override
  String get password => '密码';

  @override
  String get passwordHint => '输入您的密码';

  @override
  String get passwordValidation => '请输入您的密码';

  @override
  String get passwordMinLength => '密码至少需要6个字符';

  @override
  String get login => '登录';

  @override
  String get noAccount => '没有账户？';

  @override
  String get signUp => '注册';

  @override
  String get loginFailed => '登录失败。请检查您的凭据并重试。';

  @override
  String get loginServerUnreachable => '无法连接到我们的服务器。请检查网络，或先连接 VPN，再登录。';

  @override
  String get loginSuccess => '登录成功！';

  @override
  String get code => '代码';

  @override
  String get codeHint => '输入您的访问代码';

  @override
  String get codeValidation => '请输入您的代码';

  @override
  String get premiumLoginByCodeDescription => '要访问您的高级订阅，请输入提供给您的访问代码。';

  @override
  String get havingTrouble => '遇到问题？';

  @override
  String get signedInAs => '您当前登录所用的邮箱地址为';

  @override
  String signedInAsGuest(String account) {
    return '您当前使用$account登录。';
  }

  @override
  String get guestAccount => '访客账户';

  @override
  String get premiumImportDescription =>
      '如果由于网络限制无法加载您的高级订阅，且无法通过现有连接方式连接，您可以将从商店获取的文件导入应用。';

  @override
  String accountPlanValidUntil(String date) {
    return '有效期至 $date';
  }

  @override
  String accountPlanLocations(int count) {
    return '$count 个位置';
  }

  @override
  String get accountNoActivePlan => '未找到有效套餐。';

  @override
  String get accountSeePlans => '查看套餐';

  @override
  String get planningToExit => '打算退出？';

  @override
  String get signOut => '退出';

  @override
  String get signOutSuccess => '退出成功！';

  @override
  String get cancel => '取消';

  @override
  String get deleteAccount => '删除账户';

  @override
  String get deleteAccountConfirmation =>
      '您的账户将被永久删除，有效的高级版套餐和钱包余额也将一并清除。此操作无法撤销，我们也无法恢复您的账户。';

  @override
  String get deleteAccountSuccess => '账户已成功删除。';

  @override
  String get deleteAccountFailed => '删除账户失败';

  @override
  String get deleteAccountTitle => '确定删除账户？';

  @override
  String deleteAccountTypeToConfirm(String word) {
    return '请在下方输入 $word 以确认。';
  }

  @override
  String get deleteAccountConfirmWord => '删除';

  @override
  String get signOutTitle => '确定退出？';

  @override
  String get signOutConfirmation => '退出后，需要重新登录才能在此设备上使用高级版连接方式。';

  @override
  String get settingsMarketplace => 'PREMIUM';

  @override
  String get marketplaceDescription => '获得快速可靠的高级\nVPN访问权限。';

  @override
  String get loggedIn => '已登录';

  @override
  String get loginOrRegister => '登录或注册';

  @override
  String get premiumActive => '高级版已启用';

  @override
  String get premiumFromFileNote => '您正在使用文件中的高级版。仅当这是您自己的账户时才需要登录。';

  @override
  String get loginByCode => '使用代码登录';

  @override
  String get backToLoginByEmail => '返回电子邮件登录';

  @override
  String get connectionRequired => '需要连接';

  @override
  String get connectionRequiredDescription =>
      '要完成安全的登录或注册过程，您必须首先使用可用的连接方法之一建立连接。';

  @override
  String get speedTestFailed => '速度测试失败，请重试。';

  @override
  String get speedTestConnectionUnstable => '您的网络连接似乎较慢或不稳定。';

  @override
  String speedTestMayUse(int megabytes) {
    return '最多约使用 $megabytes MB 流量';
  }

  @override
  String speedTestUsed(int megabytes) {
    return '本次测试约使用了 $megabytes MB 流量';
  }

  @override
  String get tvHoldOkToReorder => '长按 OK 键调整顺序';

  @override
  String get tvMoveModeHint => '▲ ▼ 移动 · OK 完成';

  @override
  String get channelInviteTitle => '加入我们的 Telegram 频道';

  @override
  String get channelInviteMessage =>
      '我们会在频道发布新版本、网络状况和使用技巧（英文）。这是 Defyx 的官方频道，你随时知道从哪里获取正版应用。';

  @override
  String get channelInviteOpen => '打开频道';

  @override
  String get channelInviteDismiss => '不用了';

  @override
  String get privateDnsTitle => '已开启私人 DNS';

  @override
  String privateDnsMessage(String host) {
    return '您的手机会将 DNS 查询发送到 $host。如果连接后网站无法打开，请在网络设置中将私人 DNS 设为“自动”或“关闭”。';
  }

  @override
  String get privateDnsOpenSettings => '打开设置';

  @override
  String get privateDnsDismiss => '以后再说';

  @override
  String get unofficialCopyTitle => '这不是 Defyx 官方应用';

  @override
  String get unofficialCopyMessage =>
      '此副本不是我们制作的，我们无法得知其中被更改了什么，也不知道它是否安全。官方版本完全免费。';

  @override
  String get unofficialCopyBlocked => '此副本不安全，因此我们已阻止它连接。官方版本完全免费。';

  @override
  String get unofficialCopyFromGithub => '通过 GitHub：';

  @override
  String get unofficialCopyGithubSteps => '请先下载文件，再删除此副本，然后打开该文件。';

  @override
  String get unofficialCopyFromPlay => '通过 Google Play：';

  @override
  String get unofficialCopyPlaySteps => '请先删除此副本，再安装 Defyx。';

  @override
  String get unofficialCopyDownload => '从 GitHub 下载';

  @override
  String get unofficialCopyOpenPlay => '打开 Google Play';

  @override
  String get unofficialCopyLater => '以后再说';

  @override
  String get unofficialCopyDismiss => '关闭';

  @override
  String get marketplaceInfoDescription => '此高级订阅直接购自 Defyx。';

  @override
  String get marketplaceInfoRemainingData => '剩余流量';

  @override
  String get marketplaceInfoRemainingTime => '剩余时间';

  @override
  String get marketplaceInfoGigabytes => 'GB';

  @override
  String get marketplaceInfoMegabytes => 'MB';

  @override
  String get marketplaceInfoDays => '天';

  @override
  String get marketplaceInfoUsageError => '无法加载用量信息。请检查网络连接后重试。';

  @override
  String get marketplaceInfoRetry => '重试';

  @override
  String get marketplaceInfoJumpDescription => '在不更改位置的情况下切换服务器。';

  @override
  String get marketplaceInfoJumpNoServer => '这个国家目前没有其他服务器。请换一个国家或连接方式试试。';

  @override
  String get marketplaceInfoJump => '切换';

  @override
  String get marketplaceInfoJumpSuccess => '服务器切换成功。';

  @override
  String get marketplaceInfoJumpFailed => '无法切换服务器';

  @override
  String get jumpDisconnectTitle => 'VPN 将断开连接';

  @override
  String get jumpDisconnectMessage => '切换服务器会断开您的 VPN。是否继续？';

  @override
  String get jumpDisconnectConfirm => '是，切换服务器';

  @override
  String get privacyNoticeTitle => '隐私声明';

  @override
  String get privacyNoticeIntro => 'DefyxVPN 发送哪些数据以及发送到哪里：';

  @override
  String get privacyNoticeConnection =>
      '应用启动和连接时，会获取连接设置，并根据您的 IP 地址识别您的网络服务提供商，所用的是 DefyxVPN 的服务器以及 freeipapi.com、ip.sb 等 IP 查询服务。登录高级版时会发送您的账户信息。';

  @override
  String get privacyNoticeTelemetry =>
      '使用统计和崩溃报告会发送至 Google Firebase，其中包括您的网络服务提供商名称、连接方式以及 VPN 出口所在国家。如不希望发送，可在“设置”>“隐私”中关闭“发送诊断数据”。 在 Windows 和 Linux 上，DefyxVPN 会将崩溃诊断数据转发至 Cloud Firestore。';

  @override
  String get privacyNoticeTelemetryOptIn =>
      '仅在您于下方允许时：使用统计和崩溃报告会发送至 Google Firebase，其中包括您的网络服务提供商名称、连接方式以及 VPN 出口所在国家。 在 Windows 和 Linux 上，DefyxVPN 会将崩溃诊断数据转发至 Cloud Firestore。';

  @override
  String get privacyNoticeShareDiagnostics => '发送使用统计和崩溃报告';

  @override
  String get privacyNoticeChangeLater => '您可以随时在“设置”>“隐私”中更改此选择。';

  @override
  String get privacyNoticeAds => '广告由 Google AdMob 提供，它可能会征求您对个性化广告的同意。';

  @override
  String get privacyNoticeSpeedTest => '运行测速时，测速结果会发送至 Cloudflare。';

  @override
  String get privacyNoticeUsageCount =>
      '连接期间，应用每天会向 DefyxVPN 的服务器发送一次匿名计数：平台及是否为电视、应用版本、您获取应用的渠道、应用的签名密钥（仅 Android），以及您是否发送使用统计。不会保存任何标识符、账户或 IP 地址，这只是让我们了解有多少人在使用 DefyxVPN，以及哪些安装包是我们发布的。非我们发布的副本还会发送其应用名称和包名。';

  @override
  String get privacyNoticeOwnTraffic =>
      'VPN 连接期间，应用自身的连接也会经过 VPN，建立 VPN 本身的连接除外。';

  @override
  String get privacyNoticeLocal => '您的网络服务提供商名称还会保存在本设备上，以加快之后的连接。';

  @override
  String get privacyNoticeVpnProfile => '继续即表示您同意安装 VPN 配置文件。';

  @override
  String get privacyNoticeGotIt => '知道了';

  @override
  String get settingsShareDiagnostics => '发送诊断数据';

  @override
  String get settingsShareDiagnosticsNote =>
      '使用统计和崩溃报告，包括您的网络服务提供商名称、连接方式以及 VPN 出口所在国家。';

  @override
  String get adTapToLearnMore => '点按了解更多';

  @override
  String get adClickToLearnMore => '点击了解更多';

  @override
  String get premiumTitle => '高级版';

  @override
  String get premiumTabAccount => '账户';

  @override
  String get premiumTabPlans => '套餐';

  @override
  String get premiumTabWallet => '钱包';

  @override
  String get premiumTabSupport => '支持';

  @override
  String get selectPlanDuration => '请选择您要购买的套餐时长：';

  @override
  String get premiumPlansLoadFailed => '无法加载套餐。请检查网络后重试。';

  @override
  String get premiumPlansRetry => '重试';

  @override
  String creditsPrice(String price) {
    return '$price 点数';
  }

  @override
  String creditsPriceRange(String min, String max) {
    return '$min–$max 点数';
  }

  @override
  String get premiumChooseDevices => '需要几台设备？';

  @override
  String premiumDeviceCount(int count) {
    return '$count 台设备';
  }

  @override
  String premiumDataVolume(String gb) {
    return '$gb GB';
  }

  @override
  String get premiumUnlimitedData => '无限流量';

  @override
  String premiumDeviceOption(String devices, String volume) {
    return '$devices，$volume';
  }

  @override
  String get choose => '选择';

  @override
  String get payNow => '立即支付';

  @override
  String get whatYoullGet => '您将获得';

  @override
  String get months => '个月';

  @override
  String get subscriptionSuccess => '套餐订阅成功！';

  @override
  String get selectTopUpAmount => '请选择钱包充值金额：';

  @override
  String get paymentSuccessful => '支付成功';

  @override
  String get walletToppedUp => '您的钱包已充值';

  @override
  String get continueAction => '继续';

  @override
  String get purchaseCredits => '购买点数';

  @override
  String get back => '返回';

  @override
  String get selectAmount => '请选择金额';

  @override
  String get balance => '余额';

  @override
  String get topUp => '充值';

  @override
  String get registerToAccessPremium => '您需要注册才能使用高级功能。';

  @override
  String get continueWithApple => '通过 Apple 继续';

  @override
  String get goToLoginSection => '前往登录';

  @override
  String get easyLogin => '快速登录';

  @override
  String get needHelp => '需要帮助？';

  @override
  String get supportContactDescription => '请通过以下渠道联系我们的支持团队：';

  @override
  String get telegram => 'Telegram';

  @override
  String get website => '网站';

  @override
  String get settingsMethodsPremium => '高级';

  @override
  String get settingsMethodsMarket => '商店';

  @override
  String get settingsMethodsBuiltIn => '内置';

  @override
  String get settingsMethodsRewards => '奖励';

  @override
  String settingsMethodsOnCount(int active, int total) {
    return '$active/$total';
  }

  @override
  String settingsMethodsBySeller(String seller) {
    return '由 $seller 提供';
  }

  @override
  String settingsMethodsDaysLeft(int days) {
    return '剩余 $days 天';
  }

  @override
  String get settingsMethodsExpired => '已过期';

  @override
  String get settingsMethodsSubscription => '订阅';

  @override
  String get settingsMethodsBestFirst => '按最佳连接排序';

  @override
  String get settingsMethodsFastestFirst => '按速度排序';

  @override
  String get premiumLandingHeadline => '解锁';

  @override
  String get premiumLandingSubheadline => '更多可能';

  @override
  String get premiumLandingDescription =>
      '专享独立服务器、自选位置、无广告体验、AI 助手优先解答，以及团队的支持';

  @override
  String get premiumLandingDescriptionNoAssistant =>
      '专享独立服务器、自选位置、无广告体验，以及团队的支持';

  @override
  String get premiumFeatureDedicatedServers => '独立服务器';

  @override
  String get premiumFeatureAdFree => '无广告';

  @override
  String get premiumFeatureChooseLocation => '自选位置';

  @override
  String get premiumFeatureHigherSpeeds => '更快速度';

  @override
  String get premiumFeatureFewerDrops => '更少断线';

  @override
  String get premiumFeatureSeveralDevices => '多设备同时使用';

  @override
  String get premiumUnlockAccess => '立即解锁';

  @override
  String get premiumLetsExplore => '开始探索';

  @override
  String get premiumUserArea => '用户中心';

  @override
  String get premiumLandingHeadlineActive => '已解锁';

  @override
  String get premiumLandingDescriptionActive =>
      '您的高级版订阅已生效。尽享独立服务器、自选位置、无广告体验，以及 AI 助手和团队的支持';

  @override
  String get premiumLandingDescriptionActiveNoAssistant =>
      '您的高级版订阅已生效。尽享独立服务器、自选位置、无广告体验，以及团队的支持';

  @override
  String get nextConfigAction => '下一个';

  @override
  String nextConfig(String action) {
    return '$action配置';
  }

  @override
  String get configNavOr => '或';

  @override
  String get configNavGroup => '分组';

  @override
  String get configNavPrevious => '上一个';

  @override
  String get configNavNextConfig => '下一个配置';

  @override
  String get configNavPreviousConfig => '上一个配置';

  @override
  String get configNavNextGroup => '下一个分组';

  @override
  String get configNavPreviousGroup => '上一个分组';

  @override
  String get assistantTitle => 'Defyx 助手';

  @override
  String get assistantGreeting =>
      '请用一条消息描述您的问题：出了什么问题、您尝试过什么、使用的是哪种连接方式。一条完整的消息能让您更快得到更好的回答。';

  @override
  String get assistantInputHint => '用一条消息写下您的完整问题…';

  @override
  String get assistantSend => '发送';

  @override
  String get assistantTyping => '正在输入…';

  @override
  String get assistantHeld => '这个问题需要我们团队的人员处理。请提交工单，他们会在这里回复您。';

  @override
  String get assistantForwarded => '我们已将您的消息转给支持团队。回复可能需要一些时间，请稍后回来查看。';

  @override
  String get assistantBusy => '我现在有点忙。请一分钟后再试，或提交工单。';

  @override
  String get assistantFailed => '我暂时无法回答。请稍后再试，或提交工单。';

  @override
  String get assistantSolved => '已解决';

  @override
  String get assistantNotSolved => '未解决，提交工单';

  @override
  String get assistantOpenTicket => '提交工单';

  @override
  String get assistantThanks => '很高兴能帮到您！';

  @override
  String assistantTicketOpened(int id, String title) {
    return '工单 #$id 已创建：$title';
  }

  @override
  String assistantTicketClosed(int id) {
    return '工单 #$id 已关闭。';
  }

  @override
  String get assistantTicketBanner => '支持团队正在处理您的工单。您现在发送的消息会转给他们，他们的回复会显示在这里。';

  @override
  String get assistantSupportTeam => '支持团队';

  @override
  String get assistantPreparing => '正在准备聊天…';

  @override
  String get assistantStartFailed => '无法打开聊天。请检查网络连接后重试。';

  @override
  String get assistantRetry => '重试';

  @override
  String get assistantOff => '聊天暂时不可用。您仍然可以通过工单表单联系我们。';

  @override
  String get assistantOpenForm => '打开工单表单';

  @override
  String get assistantSendFailed => '消息未发送，请重试。';

  @override
  String get assistantTooMany => '您这一小时提问太多了。请稍等片刻，或提交工单。';

  @override
  String get assistantName => 'DEFYX';

  @override
  String get assistantHint => '需要帮助吗？';

  @override
  String get assistantAiNotice =>
      '我们不对 AI 回答承担责任；支持团队可能会阅读您的聊天。请勿发送密码或配置链接。我们会删除个人信息，用于训练的聊天会先匿名化，聊天记录 90 天后删除。';

  @override
  String get assistantGetPremium => '开通高级版';

  @override
  String get assistantNotSolvedPremium => '未解决，开通高级版';

  @override
  String get assistantHeldFree => '这个问题需要我们团队的人员处理。开通高级版后，您可以提交工单，他们会在这里回复您。';

  @override
  String get assistantBusyFree => '现在提问的人很多，请一分钟后再试。高级版用户的问题会优先回答。';

  @override
  String get assistantFailedFree => '我暂时无法回答。请稍后再试。';

  @override
  String get assistantTooManyFree => '您这一小时提问太多了。请稍等片刻。';

  @override
  String get assistantOffFree => '聊天暂时不可用，请稍后再试。开通高级版后，您可以通过工单表单联系我们。';

  @override
  String get assistantTicketPremium => '工单仅限高级版用户使用。';

  @override
  String get navVpn => 'VPN';

  @override
  String get stories => '故事';

  @override
  String get storyReadMore => '了解更多';

  @override
  String get storyHoldToPause => '长按暂停';

  @override
  String get storyLike => '喜欢';

  @override
  String get storyMute => '不再显示类似的故事';

  @override
  String get storyMuteQuestion => '不再显示类似的故事？';

  @override
  String get storyMuteYes => '是的！';

  @override
  String get storyMuteCancel => '取消';

  @override
  String storyMuteTopicQuestion(String topic) {
    return '不再显示“$topic”主题的故事？';
  }

  @override
  String get setupWizardTitle => '开始使用';

  @override
  String get setupWizardIntro => '这是你第一次使用 Defyx，以下步骤将逐步完成设置。';

  @override
  String setupWizardStepLabel(int number) {
    return '第 $number 步';
  }

  @override
  String get setupWizardStepProfile => '创建配置文件';

  @override
  String get setupWizardStepFlowline => '获取 Flowline';

  @override
  String get setupWizardStepConfiguration => '配置';

  @override
  String get notificationOpenLink => '打开';

  @override
  String get insightsTitle => '洞察';

  @override
  String get insightsHeadlineIs => '';

  @override
  String get insightsHeadlineTrust => '值得你信赖';

  @override
  String get insightsCheckConnected => '已连接 VPN';

  @override
  String get insightsCheckLocation => '位置已隐藏';

  @override
  String get insightsCheckSameCountry => '与你在同一国家';

  @override
  String get insightsCheckDnsActive => 'DNS 已生效';

  @override
  String get insightsCheckNoDnsLeaks => '无 DNS 泄漏';

  @override
  String get insightsCheckIpHidden => 'IP 已隐藏';

  @override
  String get insightsCheckPassed => '已通过';

  @override
  String get insightsCheckFailed => '未受保护';

  @override
  String get insightsCheckUnknown => '尚未检查';

  @override
  String get insightsCheckMeasuring => '正在检查';

  @override
  String insightsActivityDays(int days) {
    return '最近 $days 天的活动';
  }

  @override
  String get insightsDataUse => '流量使用';

  @override
  String get insightsDataUseApps => '你的应用';

  @override
  String get insightsDataUseOwn => 'Defyx 自身';

  @override
  String insightsDataUseAtLeast(String amount) {
    return '至少 $amount';
  }

  @override
  String insightsDataUseInfo(int days) {
    return '过去 $days 天里你的应用通过 Defyx 接收和发送的流量。Defyx 自身寻找和保持连接也需要流量，但无法全部统计，所以显示“至少”。';
  }

  @override
  String get insightsLiveData => '实时流量';

  @override
  String insightsLiveDataInfo(int seconds) {
    return '过去 $seconds 秒里你的应用通过 Defyx 发送和接收的流量。连接期间每隔几秒更新一次。';
  }

  @override
  String get insightsWeeklyUsage => '每周流量';

  @override
  String insightsWeeklyUsageInfo(int days) {
    return '过去 $days 天里你的应用每天通过 Defyx 发送和接收的流量。点击某一天查看总量。';
  }

  @override
  String get insightsPremiumOnly => '仅限高级版';

  @override
  String get insightsTopProtocols => '常用协议';

  @override
  String get insightsTopLocations => '常用位置';

  @override
  String get insightsOther => '其他';

  @override
  String insightsDuration(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String insightsMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get insightsNoActivity => '暂无活动。连接后会显示在这里。';

  @override
  String get insightsPrivacyNote => '仅在本设备保存 14 天，不会发送到任何地方。';

  @override
  String get insightsClearHistory => '清除记录';

  @override
  String get insightsClearConfirm => '删除本设备上的 Defyx 记录？此操作无法撤销。';

  @override
  String get insightsClearYes => '删除';

  @override
  String get insightsSecure => '连接安全';

  @override
  String get insightsNotSecure => '连接不安全';

  @override
  String get insightsTapToConnect => '点击锁即可连接';

  @override
  String get insightsShieldTitle => '你的护盾';

  @override
  String get insightsShieldInfo =>
      '当你已连接且没有检查未通过时，它是绿色的；未连接或有检查未通过时，它是琥珀色的。点击某项检查即可了解它的含义。';

  @override
  String get insightsCheckInfoConnected => '你的流量经过 Defyx 的加密隧道，你所在的网络无法读取或篡改它。';

  @override
  String get insightsCheckInfoDnsActive =>
      '网站域名通过隧道解析，而不是由你的网络服务商解析，所以它看不到你打开了哪些网站。';

  @override
  String get insightsCheckInfoNoDnsLeaks =>
      '确保查询网站地址时不会绕过隧道发给你的网络服务商。连接后，Defyx 会用自己的服务检测；检测完成前不会打勾。';

  @override
  String get insightsCheckInfoLocation => '网站看到的是另一个国家，而不是你所在的国家。';

  @override
  String get insightsCheckInfoSameCountry =>
      'VPN 服务器就在你所在的国家。网站看到的是它的地址，而不是你的，但看到的仍是同一个国家。换成其他国家的服务器，这一点也能隐藏。';

  @override
  String get insightsCheckInfoIpHidden => '网站看到的是 VPN 的地址，而不是你自己的。';

  @override
  String insightsCheckNow(String state) {
    return '当前：$state';
  }

  @override
  String insightsActivityInfo(int days) {
    return '过去 $days 天里 Defyx 每天保护你的时长。点击柱状条查看当天。';
  }

  @override
  String get insightsTopProtocolsInfo => '保护你时间最长的连接方式。Defyx 会为你的网络选择效果最好的方式。';

  @override
  String get insightsTopLocationsInfo => '你的流量出口所在的国家，按时长排序。';

  @override
  String insightsAboutPart(String part) {
    return '关于$part';
  }

  @override
  String get insightsPremiumFreeNow => 'Premium 功能，暂时免费';

  @override
  String get premiumFeatureInsights => '连接洞察';

  @override
  String get premiumFeatureFreeNow => '暂时免费';

  @override
  String get assistantPremiumOnly =>
      'Defyx 助手是高级版功能：由我们的 AI 快速解答，需要人工时还可以向支持团队提交工单。';

  @override
  String get assistantShareDetails => '共享账户和设备信息';

  @override
  String get assistantShareDetailsNote => '您向助手提问时，它会看到您的余额、订单、付款、工单和设备信息。';

  @override
  String get assistantHelpImprove => '帮助改进 AI';

  @override
  String get assistantHelpImproveNote => '匿名化的聊天有助于我们改进助手。';

  @override
  String get settingsAssistantSection => '助手';

  @override
  String get assistantAiShortNotice => 'AI 回答可能有误！';

  @override
  String get assistantMoreDetails => '更多详情';

  @override
  String get assistantTicketTitle => '提交工单？';

  @override
  String get assistantTicketBody => '支持团队会阅读此聊天，并在这里回复您。';

  @override
  String get assistantTicketSettings =>
      '应用设置会一并发送，方便我们更快帮您。您选择的应用和网站只计数量，不会列出名称。';

  @override
  String get assistantAttachLogs => '附上应用日志（IP、服务器和密钥会被删除）';

  @override
  String get assistantTicketConfirm => '提交';

  @override
  String get premiumFeatureAiAssistant => '优先 AI 支持';

  @override
  String get premiumFeatureSupportTickets => '支持工单';

  @override
  String get assistantTeaserExample => '示例';

  @override
  String get assistantTeaserQuestion => 'VPN 已连接，但网站都打不开。';

  @override
  String get assistantTeaserAnswer => '在设置里换一种连接方式，然后重新连接。如果还是不行，我们的团队会帮您查看。';

  @override
  String get insightsTitleConnectedPassed => '已连接 VPN';

  @override
  String get insightsTitleConnectedFailed => '未连接 VPN';

  @override
  String get insightsTitleDnsActivePassed => 'DNS 已启用';

  @override
  String get insightsTitleDnsActiveFailed => 'DNS 已停用';

  @override
  String get insightsTitleNoDnsLeaksPassed => '无 DNS 泄漏';

  @override
  String get insightsTitleNoDnsLeaksFailed => 'DNS 正在泄漏';

  @override
  String get insightsTitleLocationPassed => '你的位置已隐藏';

  @override
  String get insightsTitleLocationFailed => '你的位置已暴露';

  @override
  String get insightsTitleIpHiddenPassed => '你的 IP 已隐藏';

  @override
  String get insightsTitleIpHiddenFailed => '你的 IP 已暴露';

  @override
  String get confirm => '确认';

  @override
  String assistantInLine(int position, num minutes) {
    final intl.NumberFormat minutesNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String minutesString = minutesNumberFormat.format(minutes);

    return '现在提问的人很多。您排在第 $position 位，大约还需 $minutesString 分钟。可以先关闭聊天，回答会保存在这里。';
  }

  @override
  String get assistantInLineFree => '高级版用户的问题会优先回答。';

  @override
  String get networkStatusCut => '目前境外网络已被切断，不是你设备的问题。';

  @override
  String get networkStatusOffline => '没有网络连接，请检查 Wi-Fi 或移动数据。';

  @override
  String failedTryDeepScan(String deepScan) {
    return '网络较弱？请在设置中打开“$deepScan”后重试。';
  }

  @override
  String failedBuiltInOff(String reset) {
    return '内置方式已全部关闭。请在设置中点击“$reset”重新开启。';
  }

  @override
  String get configFeedbackQuestion => '您的连接质量如何？';

  @override
  String get configFeedbackLike => '喜欢';

  @override
  String get configFeedbackDislike => '不喜欢';

  @override
  String get settingsQualityChecks => '自动检查';

  @override
  String get settingsQualityChecksNote =>
      '会多用一点流量，以便更早发现连接变慢或失效，并建议下一个配置。每天最多几 MB。使用移动数据时会自动暂停。';

  @override
  String get settingsConfigFeedback => '连接反馈';

  @override
  String get settingsConfigFeedbackNote => '连接后不久会询问您的连接质量如何。';

  @override
  String get slowConnectionOffer => '当前连接较慢。试试下一个配置，可能会更快。';

  @override
  String get failingConnectionOffer => '已连接，但应用收不到响应。试试下一个配置。';

  @override
  String get deadConnectionOffer => '当前连接已失效。试试下一个配置。';

  @override
  String get slowConnectionAgain => '当前连接较慢。重新连接可能会改善。';

  @override
  String get failingConnectionAgain => '已连接，但应用收不到响应。重新连接可能会解决。';

  @override
  String get deadConnectionAgain => '当前连接已失效。请重新连接。';

  @override
  String get slowConnectionNext => '下一个配置';

  @override
  String get connectAgain => '重新连接';

  @override
  String get slowConnectionNotNow => '以后再说';

  @override
  String vpnNoticeConnected(String method) {
    return '已通过 $method 连接';
  }

  @override
  String get vpnNoticeFailed => '连接失败';

  @override
  String get vpnNoticeNothingConnected => '没有配置能连接成功。请打开 Defyx 重试。';

  @override
  String get vpnNoticeAlerts => '连接问题';

  @override
  String get supportFormGreeting => '请把所有内容写在一条消息里，点击“发送”，然后等待回复。无需再次发消息。';

  @override
  String get supportFormSteps => '流程说明';

  @override
  String get supportFormStepWrite => '写清所有情况';

  @override
  String get supportFormStepSend => '点击“发送”';

  @override
  String get supportFormStepWait => '等待回复';

  @override
  String get supportFormStepWaitSupport => '等待客服回复';

  @override
  String get supportFormTopic => '是关于什么的问题？';

  @override
  String get supportFormSkip => '跳过';

  @override
  String get supportFormHints => '这些信息很有帮助：';

  @override
  String get supportFormHintWhat => '发生了什么？从什么时候开始？';

  @override
  String get supportFormHintError => '如有报错，请写出完整的错误文字';

  @override
  String get supportFormHintTried => '您已经试过哪些方法？';

  @override
  String get supportFormMessage => '请在这里写清所有情况…';

  @override
  String get supportFormNotSent => '尚未发送。请补充遗漏的内容，然后点击“发送”。';

  @override
  String get supportFormTooShort => '请再多写一点：发生了什么？从什么时候开始？';

  @override
  String get supportFormQuestionSent => '✅ 问题已发送。回复会显示在这里，无需再次发消息。';

  @override
  String get supportFormFollowUp => '还有要补充的吗？请写在一条消息里，然后点击“发送”。';

  @override
  String get supportFormNewQuestion => '新问题';

  @override
  String get supportFormForgot => '我还有遗漏';

  @override
  String get supportFormForgotPrompt => '遗漏了什么？请写在一条消息里，然后点击“发送”。只能补充一次。';

  @override
  String supportFormWaiting(int id) {
    return '工单 #$id 正在由客服处理。请等待回复，回复会显示在这里，无需再次发消息。';
  }

  @override
  String supportFormAnswered(int id) {
    return '客服已回复工单 #$id。';
  }

  @override
  String get supportFormReplyPrompt => '还需要帮助？请把所有内容写在一条消息里，然后点击“发送”，等待客服回复。';

  @override
  String get supportFormHeldBack => '未发送。您的工单正在由客服处理，请等待回复。';

  @override
  String get supportFormClosed => '该工单已关闭。如仍需帮助，请提出新问题。';

  @override
  String get supportFormTicketBody => '您的问题会原样提交给支持团队。之后请在这里等待回复，无需再次发消息。';

  @override
  String get supportFormTicketSend => '提交工单';

  @override
  String get crashLogs => '崩溃日志';

  @override
  String get crashLogsNote => '之前运行时的崩溃，仅保存在此设备上。复制后可发送给客服。';

  @override
  String get crashLogsEmpty => '此设备上没有记录到崩溃。';

  @override
  String get crashLogsCopied => '崩溃日志已复制到剪贴板';

  @override
  String get crashLogCore => '核心崩溃';

  @override
  String get crashLogTunnel => '隧道崩溃';

  @override
  String get crashLogRecovered => '核心错误，应用未退出';

  @override
  String get spokenDisconnecting => '正在断开连接';

  @override
  String get spokenCoreDown => 'VPN 无法工作';

  @override
  String get spokenStopConnecting => '停止连接';

  @override
  String spokenConfigStep(int step, int total) {
    return '第 $step 个配置，共 $total 个';
  }

  @override
  String spokenConfigStepOnly(int step) {
    return '第 $step 个配置';
  }

  @override
  String spokenConnectedFor(int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours 小时 ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes 分钟',
    );
    return '已连接 $_temp0$_temp1';
  }

  @override
  String spokenLocation(String country) {
    return '位置：$country';
  }

  @override
  String spokenPing(String ms) {
    return '延迟：$ms 毫秒';
  }

  @override
  String get spokenPingMeasuring => '正在测量延迟';

  @override
  String get spokenPingAgain => '重新测量';

  @override
  String get spokenStartSpeedTest => '开始速度测试';

  @override
  String get spokenStopSpeedTest => '停止速度测试';

  @override
  String get spokenRefresh => '刷新';

  @override
  String get spokenAdd => '添加';

  @override
  String spokenRemove(String name) {
    return '移除 $name';
  }

  @override
  String get spokenShowPassword => '显示密码';

  @override
  String get spokenHidePassword => '隐藏密码';

  @override
  String get spokenNextStory => '下一个故事';

  @override
  String get spokenPreviousStory => '上一个故事';

  @override
  String get spokenAd => '广告';

  @override
  String get spokenCopies => '复制';

  @override
  String get spokenCopied => '已复制';
}
