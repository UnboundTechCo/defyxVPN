// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Defyx VPN';

  @override
  String get headerTitleFirst => 'D';

  @override
  String get headerTitleRest => 'efyx';

  @override
  String get splashSubtitle =>
      'Создан для безопасного доступа в интернет,\nразработан для всех, везде';

  @override
  String get connect => 'Подключить';

  @override
  String get disconnect => 'Отключить';

  @override
  String get connected => 'Подключено';

  @override
  String get disconnected => 'Отключено';

  @override
  String get connecting => 'Подключение';

  @override
  String connectingVia(String groupName) {
    return 'ПОДКЛЮЧЕНИЕ ЧЕРЕЗ $groupName';
  }

  @override
  String get switchingMethod => 'ПЕРЕКЛЮЧЕНИЕ МЕТОДА';

  @override
  String get speedTest => 'Тест скорости';

  @override
  String get download => 'ЗАГРУЗКА';

  @override
  String get upload => 'ВЫГРУЗКА';

  @override
  String get ping => 'ПИНГ';

  @override
  String get latency => 'ЗАДЕРЖКА';

  @override
  String get jitter => 'ДЖИТТЕР';

  @override
  String get packetLoss => 'ПОТЕРЯ ПАКЕТОВ';

  @override
  String get tapHere => 'НАЖМИТЕ ЗДЕСЬ';

  @override
  String get settings => 'Настройки';

  @override
  String get introduction => 'Введение';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get termsAndConditions => 'Условия использования';

  @override
  String get ourWebsite => 'Наш веб-сайт';

  @override
  String get marketplace => 'Магазин';

  @override
  String get support => 'Поддержка';

  @override
  String get telegramBot => 'Телеграм-бот';

  @override
  String get sourceCode => 'Исходный код';

  @override
  String get openSourceLicenses => 'Лицензии с открытым исходным кодом';

  @override
  String get betaCommunity => 'Бета-сообщество';

  @override
  String get close => 'Закрыть';

  @override
  String get copyLogs => 'Копировать логи';

  @override
  String get logsCopied => 'Логи скопированы в буфер обмена';

  @override
  String get appLogs => 'Логи';

  @override
  String get appLogsEmpty => 'Логов пока нет.';

  @override
  String get autoRefresh => 'Автообновление';

  @override
  String get clear => 'Очистить';

  @override
  String get quickMenu => 'Быстрое меню';

  @override
  String get noInternet => 'Нет интернета';

  @override
  String get error => 'Ошибка';

  @override
  String get loading => 'Загрузка';

  @override
  String get analyzing => 'Анализ';

  @override
  String get mbps => 'Мбит/с';

  @override
  String get ms => 'мс';

  @override
  String get language => 'Язык';

  @override
  String get tips => 'СОВЕТЫ';

  @override
  String get english => 'English (Английский)';

  @override
  String get chinese => '中文 (Китайский)';

  @override
  String get persian => 'فارسی (Персидский)';

  @override
  String get russian => 'Русский';

  @override
  String get gotIt => 'Понятно';

  @override
  String get learnMore => 'УЗНАТЬ БОЛЬШЕ';

  @override
  String get defyxGoal =>
      'Цель Defyx — обеспечить безопасный доступ к общедоступной информации и свободный интернет-сёрфинг.';

  @override
  String get statusIsChilling => 'отдыхает.';

  @override
  String get statusIs => '';

  @override
  String get statusFailed => 'дал сбой.';

  @override
  String get statusHas => '';

  @override
  String get statusIsReturning => 'возвращается';

  @override
  String get statusToStandbyMode => 'в режим ожидания.';

  @override
  String get statusPluggingIn => 'подключается ...';

  @override
  String get statusPoweredUp => 'включён';

  @override
  String get statusDoingScience => 'занимается наукой ...';

  @override
  String get statusExitedMatrix => 'вышел из матрицы';

  @override
  String get statusSorry => 'нам очень жаль :(';

  @override
  String get statusConnectAlready => 'Пора подключаться';

  @override
  String get statusTestingSpeed => 'тестирует скорость ...';

  @override
  String get statusIsReady => 'готов';

  @override
  String get statusIsInTrouble => 'в беде.';

  @override
  String get statusDXcoreDown => 'DXcore недоступен.';

  @override
  String get statusToSpeedTest => 'к тесту скорости';

  @override
  String get statusYoursToShape => 'в ваших руках';

  @override
  String get settingsConnectionMethod => 'МЕТОД ПОДКЛЮЧЕНИЯ';

  @override
  String get settingsEscapeMode => 'РЕЖИМ ОБХОДА';

  @override
  String get settingsDestination => 'НАЗНАЧЕНИЕ';

  @override
  String get settingsSplitTunnel => 'РАЗДЕЛЬНОЕ ТУННЕЛИРОВАНИЕ';

  @override
  String get settingsKillSwitch => 'АВАРИЙНОЕ ОТКЛЮЧЕНИЕ';

  @override
  String get settingsDeepScan => 'ГЛУБОКОЕ СКАНИРОВАНИЕ';

  @override
  String get settingsIncluded => 'ТОЛЬКО ВЫБРАННЫЕ';

  @override
  String get splitTunnelPreferences => 'Настройки';

  @override
  String get splitTunnelModeOff => 'ВЫКЛ';

  @override
  String get splitTunnelModeExclude => 'ИСКЛЮЧИТЬ ВЫБРАННЫЕ';

  @override
  String get splitTunnelModeOnly => 'ТОЛЬКО ВЫБРАННЫЕ';

  @override
  String get splitTunnelReconnectNote =>
      'изменения настроек раздельного туннелирования вступят в силу после подключения или переподключения.';

  @override
  String get splitTunnelTabAddresses => 'АДРЕСА';

  @override
  String get splitTunnelTabApps => 'ПРИЛОЖЕНИЯ';

  @override
  String get pressBackAgainToExit => 'Нажмите «Назад» ещё раз, чтобы выйти';

  @override
  String get splitTunnelSearch => 'Поиск';

  @override
  String get splitTunnelOptions => 'ПАРАМЕТРЫ';

  @override
  String get splitTunnelImportApps => 'Импорт';

  @override
  String get splitTunnelExportApps => 'Экспорт';

  @override
  String get splitTunnelAppsCopied => 'Настройки скопированы';

  @override
  String get splitTunnelAppsImported => 'Настройки импортированы';

  @override
  String get splitTunnelAppsClipboardEmpty => 'В буфере нет списка';

  @override
  String get splitTunnelAppsClipboardFailed => 'Буфер обмена недоступен';

  @override
  String get splitTunnelAppsParseFailed => 'Нельзя импортировать этот список';

  @override
  String get splitTunnelAddressHint => 'введите здесь ...';

  @override
  String get splitTunnelInvalidDomain =>
      'введите корректный домен, например example.com';

  @override
  String get splitTunnelInvalidGeoip =>
      'введите код страны, IP-адрес или диапазон CIDR, например ir, 8.8.8.8 или 10.0.0.0/8';

  @override
  String get splitTunnelAppHint => 'введите или выберите путь ...';

  @override
  String get splitTunnelBrowseFile => 'Выбрать файл';

  @override
  String get splitTunnelBrowseFolder => 'Выбрать папку';

  @override
  String get splitTunnelNoApps => 'Приложения не найдены';

  @override
  String get splitTunnelTabCountry => 'СТРАНЫ';

  @override
  String get splitTunnelGeoSitesEmpty => 'Страны не найдены';

  @override
  String get splitTunnelGeoSitesLoadFailed =>
      'Не удалось загрузить список стран. Проверьте интернет и попробуйте снова.';

  @override
  String get splitTunnelGeoSitesRetry => 'Попробовать снова';

  @override
  String get settingsExcluded => 'КРОМЕ ВЫБРАННЫХ';

  @override
  String get settingsAtLeastOneCoreRequired =>
      'Хотя бы один метод подключения должен оставаться включённым';

  @override
  String get settingsResetToDefault => 'Сбросить';

  @override
  String get settingsAppGroup => 'ПРИЛОЖЕНИЕ';

  @override
  String get settingsHealthChecks => 'Проверка подключения';

  @override
  String get settingsPrivacy => 'Конфиденциальность';

  @override
  String get settingsAutoDetect => 'Автоопределение';

  @override
  String get settingsHapticFeedback => 'Тактильная отдача';

  @override
  String get offlineFlowlineMessage =>
      'Обновления Flowline приостановлены, так как используется автономная версия.';

  @override
  String get offlineFlowlineUndo => 'ОТМЕНИТЬ';

  @override
  String get updateAvailable => 'Доступно обновление';

  @override
  String get updateRequired => 'Требуется обновление';

  @override
  String get updateOptionalMessage =>
      'Чтобы получить максимум от приложения и насладиться последними улучшениями, пожалуйста, обновитесь до новейшей версии.';

  @override
  String get updateRequiredMessage =>
      'Для продолжения использования Defyx, пожалуйста, обновитесь до последней версии. Это обновление включает критические улучшения и необходимо для работы приложения.';

  @override
  String updateDownloadSize(String size) {
    return 'Размер загрузки: $size МБ';
  }

  @override
  String get updateDownloading =>
      'Загружаем обновление. Сообщим, когда оно будет готово.';

  @override
  String updateDownloadProgress(int percent) {
    return 'Загрузка… $percent%';
  }

  @override
  String get updateReadyToInstall =>
      'Обновление загружено. Перезапустите Defyx, чтобы установить его.';

  @override
  String get updateRestart => 'Перезапустить';

  @override
  String get updateNow => 'Обновить сейчас';

  @override
  String get notNow => 'Не сейчас';

  @override
  String get updateMethods => 'Обновить методы';

  @override
  String get importConfig => 'Импорт конфигурации';

  @override
  String get configImportDone => 'Конфигурация добавлена в список.';

  @override
  String get configImportEmpty =>
      'В этом файле нет активной конфигурации, только встроенные методы.';

  @override
  String get configImportFailed =>
      'Не удалось открыть файл. Скачайте его ещё раз и повторите.';

  @override
  String get importedConfigsNotice =>
      'Вы импортировали конфигурации из файла. Когда вы ими пользуетесь, владелец видит это устройство в своём списке.';

  @override
  String get importedConfigsRemove => 'УДАЛИТЬ';

  @override
  String get importedConfigsDeviceLimit =>
      'Этот тариф уже используется на максимальном числе устройств, поэтому его конфигурации удалены из вашего списка.';

  @override
  String get importedConfigsDeviceRemoved =>
      'Владелец этих конфигураций удалил ваше устройство, поэтому они удалены из вашего списка.';

  @override
  String get importedConfigsRemoveQuestion =>
      'Удалить импортированные конфигурации? Чтобы снова ими пользоваться, понадобится файл.';

  @override
  String get synchronization => 'Синхронизация';

  @override
  String get settingsDonation => 'Пожертвование';

  @override
  String get settingsDonationDescription =>
      'Помогите нам разрушить стены цифровой цензуры и интернет-фильтрации.';

  @override
  String get settingsTrainingCenter => 'Учебный центр';

  @override
  String get settingsTrainingCenterDescription =>
      'Узнайте, как пользоваться DefyxVPN, из наших видеоуроков на YouTube.';

  @override
  String get authenticationRequired => 'Требуется аутентификация';

  @override
  String get premiumLoginDescription =>
      'Для доступа к вашим премиум-подпискам вам необходимо войти в систему или создать учетную запись на веб-сайте Defyx.';

  @override
  String get email => 'Электронная почта';

  @override
  String get emailHint => 'example@domain.com';

  @override
  String get emailValidation =>
      'Пожалуйста, введите ваш адрес электронной почты';

  @override
  String get password => 'Пароль';

  @override
  String get passwordHint => 'Введите ваш пароль';

  @override
  String get passwordValidation => 'Пожалуйста, введите ваш пароль';

  @override
  String get passwordMinLength => 'Пароль должен содержать не менее 6 символов';

  @override
  String get login => 'Войти';

  @override
  String get noAccount => 'Нет учетной записи?';

  @override
  String get signUp => 'Зарегистрироваться';

  @override
  String get loginFailed =>
      'Ошибка входа. Проверьте свои учетные данные и попробуйте снова.';

  @override
  String get loginServerUnreachable =>
      'Не удалось связаться с нашим сервером. Проверьте интернет или сначала подключитесь, а затем войдите.';

  @override
  String get loginSuccess => 'Вход выполнен успешно!';

  @override
  String get code => 'Код';

  @override
  String get codeHint => 'Введите ваш код доступа';

  @override
  String get codeValidation => 'Пожалуйста, введите ваш код';

  @override
  String get premiumLoginByCodeDescription =>
      'Для доступа к вашим премиум-подпискам введите предоставленный вам код доступа.';

  @override
  String get havingTrouble => 'Возникли проблемы?';

  @override
  String get signedInAs =>
      'Вы в настоящее время вошли в систему с адресом электронной почты';

  @override
  String signedInAsGuest(String account) {
    return 'Вы в настоящее время вошли в систему с $account.';
  }

  @override
  String get guestAccount => 'гостевой учётной записью';

  @override
  String get premiumImportDescription =>
      'Если ваши премиум-подписки не загружаются из-за интернет-ограничений и вы не можете подключиться доступными методами, импортируйте в приложение файл, полученный в Магазине.';

  @override
  String accountPlanValidUntil(String date) {
    return 'Действует до $date';
  }

  @override
  String accountPlanLocations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count локации',
      many: '$count локаций',
      few: '$count локации',
      one: '$count локация',
    );
    return '$_temp0';
  }

  @override
  String get accountNoActivePlan => 'Активный план не найден.';

  @override
  String get accountSeePlans => 'Посмотреть планы';

  @override
  String get planningToExit => 'Планируете выйти?';

  @override
  String get signOut => 'Выйти';

  @override
  String get signOutSuccess => 'Выход выполнен успешно!';

  @override
  String get cancel => 'Отмена';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountConfirmation =>
      'Ваш аккаунт будет удален навсегда вместе с активным премиум-тарифом и балансом кошелька. Это действие нельзя отменить, и мы не сможем восстановить аккаунт.';

  @override
  String get deleteAccountSuccess => 'Аккаунт успешно удален.';

  @override
  String get deleteAccountFailed => 'Не удалось удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String deleteAccountTypeToConfirm(String word) {
    return 'Для подтверждения введите $word ниже.';
  }

  @override
  String get deleteAccountConfirmWord => 'УДАЛИТЬ';

  @override
  String get signOutTitle => 'Выйти из аккаунта?';

  @override
  String get signOutConfirmation =>
      'Чтобы снова пользоваться премиум-способами подключения на этом устройстве, нужно будет снова войти в аккаунт.';

  @override
  String get settingsMarketplace => 'PREMIUM';

  @override
  String get marketplaceDescription =>
      'Получите премиум-доступ к VPN с\nбыстрыми и надежными подключениями.';

  @override
  String get loggedIn => 'ВХОД ВЫПОЛНЕН';

  @override
  String get loginOrRegister => 'ВОЙТИ ИЛИ ЗАРЕГИСТРИРОВАТЬСЯ';

  @override
  String get premiumActive => 'PREMIUM АКТИВЕН';

  @override
  String get premiumFromFileNote =>
      'Вы пользуетесь Premium из файла. Входите, только если это ваш собственный аккаунт.';

  @override
  String get loginByCode => 'Войти по коду';

  @override
  String get backToLoginByEmail => 'Вернуться к входу по электронной почте';

  @override
  String get connectionRequired => 'Требуется подключение';

  @override
  String get connectionRequiredDescription =>
      'Чтобы завершить безопасный процесс входа или регистрации, вы должны сначала установить соединение, используя один из доступных методов подключения.';

  @override
  String get speedTestFailed =>
      'Тест скорости не удался. Пожалуйста, попробуйте снова.';

  @override
  String get speedTestConnectionUnstable =>
      'Похоже, ваше соединение медленное или нестабильное.';

  @override
  String speedTestMayUse(int megabytes) {
    return 'Расходует примерно до $megabytes МБ';
  }

  @override
  String speedTestUsed(int megabytes) {
    return 'Тест израсходовал около $megabytes МБ';
  }

  @override
  String get tvHoldOkToReorder => 'Удерживайте OK, чтобы изменить порядок';

  @override
  String get tvMoveModeHint => '▲ ▼ — переместить · OK — готово';

  @override
  String get channelInviteTitle => 'Наш канал в Telegram';

  @override
  String get channelInviteMessage =>
      'Там мы пишем о новых версиях, перебоях в интернете и делимся советами (на английском). Это официальный канал Defyx, и вы всегда знаете, где взять оригинальное приложение.';

  @override
  String get channelInviteOpen => 'Открыть канал';

  @override
  String get channelInviteDismiss => 'Нет, спасибо';

  @override
  String get privateDnsTitle => 'Включён персональный DNS-сервер';

  @override
  String privateDnsMessage(String host) {
    return 'Телефон отправляет DNS-запросы на $host. Если при подключении сайты не открываются, выберите для персонального DNS-сервера «Автоматический режим» или «Отключено» в настройках сети.';
  }

  @override
  String get privateDnsOpenSettings => 'Открыть настройки';

  @override
  String get privateDnsDismiss => 'Не сейчас';

  @override
  String get unofficialCopyTitle => 'Это не оригинальное приложение Defyx';

  @override
  String get unofficialCopyMessage =>
      'Эту копию сделали не мы, поэтому мы не знаем, что в ней изменено и безопасна ли она. Оригинал бесплатный.';

  @override
  String get unofficialCopyBlocked =>
      'Эта копия небезопасна, поэтому мы запретили ей подключаться. Оригинал бесплатный.';

  @override
  String get unofficialCopyFromGithub => 'С GitHub:';

  @override
  String get unofficialCopyGithubSteps =>
      'скачайте файл сейчас, удалите эту копию, затем откройте файл.';

  @override
  String get unofficialCopyFromPlay => 'Из Google Play:';

  @override
  String get unofficialCopyPlaySteps =>
      'сначала удалите эту копию, затем установите Defyx.';

  @override
  String get unofficialCopyDownload => 'Скачать с GitHub';

  @override
  String get unofficialCopyOpenPlay => 'Открыть Google Play';

  @override
  String get unofficialCopyLater => 'Позже';

  @override
  String get unofficialCopyDismiss => 'Закрыть';

  @override
  String get marketplaceInfoDescription =>
      'Эта премиум-подписка была приобретена напрямую у Defyx.';

  @override
  String get marketplaceInfoRemainingData => 'Осталось трафика';

  @override
  String get marketplaceInfoRemainingTime => 'Осталось времени';

  @override
  String get marketplaceInfoGigabytes => 'ГБ';

  @override
  String get marketplaceInfoMegabytes => 'МБ';

  @override
  String get marketplaceInfoDays => 'дн.';

  @override
  String get marketplaceInfoUsageError =>
      'Не удалось загрузить данные об использовании. Проверьте соединение и повторите попытку.';

  @override
  String get marketplaceInfoRetry => 'Повторить';

  @override
  String get marketplaceInfoJumpDescription =>
      'Смените сервер, не меняя локацию.';

  @override
  String get marketplaceInfoJumpNoServer =>
      'Сейчас в этой стране нет другого сервера. Попробуйте другую страну или другой метод.';

  @override
  String get marketplaceInfoJump => 'Сменить';

  @override
  String get marketplaceInfoJumpSuccess => 'Сервер успешно изменён.';

  @override
  String get marketplaceInfoJumpFailed => 'Не удалось сменить сервер';

  @override
  String get jumpDisconnectTitle => 'VPN будет отключён';

  @override
  String get jumpDisconnectMessage =>
      'При смене сервера VPN отключится. Продолжить?';

  @override
  String get jumpDisconnectConfirm => 'Да, сменить сервер';

  @override
  String get privacyNoticeTitle => 'Уведомление о конфиденциальности';

  @override
  String get privacyNoticeIntro => 'Что отправляет DefyxVPN и куда:';

  @override
  String get privacyNoticeConnection =>
      'При запуске приложения и при подключении загружаются настройки подключения, а ваш интернет-провайдер определяется по IP-адресу — через серверы DefyxVPN и службы определения IP, например freeipapi.com и ip.sb. При входе в Premium отправляются данные вашей учётной записи.';

  @override
  String get privacyNoticeTelemetry =>
      'Статистика использования и отчёты о сбоях отправляются в Google Firebase. Они включают название вашего интернет-провайдера, способ подключения и страну выхода VPN. Чтобы отключить это, выключите «Отправка диагностики» в настройках, в разделе «Конфиденциальность». На Windows и Linux DefyxVPN передаёт отчёты о сбоях в Cloud Firestore.';

  @override
  String get privacyNoticeTelemetryOptIn =>
      'Только если вы разрешите это ниже: статистика использования и отчёты о сбоях отправляются в Google Firebase. Они включают название вашего интернет-провайдера, способ подключения и страну выхода VPN. На Windows и Linux DefyxVPN передаёт отчёты о сбоях в Cloud Firestore.';

  @override
  String get privacyNoticeShareDiagnostics =>
      'Отправлять статистику использования и отчёты о сбоях';

  @override
  String get privacyNoticeChangeLater =>
      'Изменить выбор можно в любое время в настройках, в разделе «Конфиденциальность».';

  @override
  String get privacyNoticeAds =>
      'Реклама предоставляется Google AdMob, который может запросить ваше согласие на её персонализацию.';

  @override
  String get privacyNoticeSpeedTest =>
      'Результаты теста скорости отправляются в Cloudflare, когда вы запускаете тест.';

  @override
  String get privacyNoticeUsageCount =>
      'Раз в день, пока вы подключены, приложение отправляет на серверы DefyxVPN анонимный подсчёт: платформу и то, телевизор ли это, версию приложения, откуда вы его получили, на Android — каким ключом оно подписано, и отправляете ли вы статистику использования. Никакие идентификаторы, учётные записи и IP-адреса не сохраняются — это лишь показывает, сколько людей пользуется DefyxVPN и какие копии приложения действительно наши. Копия, выпущенная не нами, также отправляет своё название и имя пакета.';

  @override
  String get privacyNoticeOwnTraffic =>
      'Пока VPN подключён, приложение направляет через него и собственные соединения, кроме тех, которые устанавливают сам VPN.';

  @override
  String get privacyNoticeLocal =>
      'Название вашего интернет-провайдера также хранится на этом устройстве, чтобы ускорить последующие подключения.';

  @override
  String get privacyNoticeVpnProfile =>
      'Продолжая, вы соглашаетесь установить профиль VPN.';

  @override
  String get privacyNoticeGotIt => 'Понятно';

  @override
  String get settingsShareDiagnostics => 'Отправка диагностики';

  @override
  String get settingsShareDiagnosticsNote =>
      'Статистика использования и отчёты о сбоях с названием вашего интернет-провайдера, способом подключения и страной выхода VPN.';

  @override
  String get adTapToLearnMore => 'Нажмите, чтобы узнать больше';

  @override
  String get adClickToLearnMore => 'Нажмите, чтобы узнать больше';

  @override
  String get premiumTitle => 'Премиум';

  @override
  String get premiumTabAccount => 'АККАУНТ';

  @override
  String get premiumTabPlans => 'ПЛАНЫ';

  @override
  String get premiumTabWallet => 'КОШЕЛЁК';

  @override
  String get premiumTabSupport => 'ПОДДЕРЖКА';

  @override
  String get selectPlanDuration =>
      'Выберите длительность плана, который хотите приобрести:';

  @override
  String get premiumPlansLoadFailed =>
      'Не удалось загрузить планы. Проверьте интернет и попробуйте снова.';

  @override
  String get premiumPlansRetry => 'Попробовать снова';

  @override
  String creditsPrice(String price) {
    return '$price кредитов';
  }

  @override
  String creditsPriceRange(String min, String max) {
    return '$min–$max кредитов';
  }

  @override
  String get premiumChooseDevices => 'Сколько устройств?';

  @override
  String premiumDeviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count устройства',
      many: '$count устройств',
      few: '$count устройства',
      one: '$count устройство',
    );
    return '$_temp0';
  }

  @override
  String premiumDataVolume(String gb) {
    return '$gb ГБ';
  }

  @override
  String get premiumUnlimitedData => 'Безлимит';

  @override
  String premiumDeviceOption(String devices, String volume) {
    return '$devices, $volume';
  }

  @override
  String get choose => 'Выбрать';

  @override
  String get payNow => 'Оплатить';

  @override
  String get whatYoullGet => 'Что вы получите';

  @override
  String get months => 'мес.';

  @override
  String get subscriptionSuccess => 'Подписка на план успешно оформлена!';

  @override
  String get selectTopUpAmount =>
      'Пожалуйста, выберите сумму пополнения кошелька:';

  @override
  String get paymentSuccessful => 'Оплата прошла успешно';

  @override
  String get walletToppedUp => 'Ваш кошелёк пополнен';

  @override
  String get continueAction => 'Продолжить';

  @override
  String get purchaseCredits => 'Купить кредиты';

  @override
  String get back => 'Назад';

  @override
  String get selectAmount => 'Пожалуйста, выберите сумму';

  @override
  String get balance => 'БАЛАНС';

  @override
  String get topUp => 'Пополнить';

  @override
  String get registerToAccessPremium =>
      'Для доступа к премиум-функциям необходимо зарегистрироваться.';

  @override
  String get continueWithApple => 'Продолжить с Apple';

  @override
  String get goToLoginSection => 'Перейти к разделу входа';

  @override
  String get easyLogin => 'Простой вход';

  @override
  String get needHelp => 'Нужна помощь?';

  @override
  String get supportContactDescription =>
      'Свяжитесь с нашей службой поддержки по следующим каналам:';

  @override
  String get telegram => 'Telegram';

  @override
  String get website => 'Веб-сайт';

  @override
  String get settingsMethodsPremium => 'ПРЕМИУМ';

  @override
  String get settingsMethodsMarket => 'МАГАЗИН';

  @override
  String get settingsMethodsBuiltIn => 'ВСТРОЕННЫЕ';

  @override
  String get settingsMethodsRewards => 'БОНУСЫ';

  @override
  String settingsMethodsOnCount(int active, int total) {
    return '$active из $total';
  }

  @override
  String settingsMethodsBySeller(String seller) {
    return 'от $seller';
  }

  @override
  String settingsMethodsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Осталось $days дня',
      many: 'Осталось $days дней',
      few: 'Осталось $days дня',
      one: 'Остался $days день',
    );
    return '$_temp0';
  }

  @override
  String get settingsMethodsExpired => 'Истёк';

  @override
  String get settingsMethodsSubscription => 'Подписка';

  @override
  String get settingsMethodsBestFirst => 'Лучшее соединение вверху';

  @override
  String get settingsMethodsFastestFirst => 'Самые быстрые вверху';

  @override
  String get premiumLandingHeadline => 'ОТКРОЙТЕ';

  @override
  String get premiumLandingSubheadline => 'Больше возможностей';

  @override
  String get premiumLandingDescription =>
      'Получите эксклюзивный доступ к выделенным серверам, выбору локации, работе без рекламы, приоритетным ответам нашего ИИ-ассистента и поддержке команды';

  @override
  String get premiumLandingDescriptionNoAssistant =>
      'Получите эксклюзивный доступ к выделенным серверам, выбору локации, работе без рекламы и поддержке от нашей команды';

  @override
  String get premiumFeatureDedicatedServers => 'ВЫДЕЛЕННЫЕ СЕРВЕРЫ';

  @override
  String get premiumFeatureAdFree => 'БЕЗ РЕКЛАМЫ';

  @override
  String get premiumFeatureChooseLocation => 'ВЫБОР ЛОКАЦИИ';

  @override
  String get premiumFeatureHigherSpeeds => 'ВЫСОКАЯ СКОРОСТЬ';

  @override
  String get premiumFeatureFewerDrops => 'МЕНЬШЕ ОБРЫВОВ';

  @override
  String get premiumFeatureSeveralDevices => 'НЕСКОЛЬКО УСТРОЙСТВ СРАЗУ';

  @override
  String get premiumUnlockAccess => 'ПОЛУЧИТЬ ДОСТУП';

  @override
  String get premiumLetsExplore => 'ПОСМОТРЕТЬ';

  @override
  String get premiumUserArea => 'ЛИЧНЫЙ КАБИНЕТ';

  @override
  String get premiumLandingHeadlineActive => 'ОТКРЫТО';

  @override
  String get premiumLandingDescriptionActive =>
      'Ваша подписка Premium активна. Вам доступны выделенные серверы, выбор локации, работа без рекламы и поддержка нашего ИИ-ассистента и команды';

  @override
  String get premiumLandingDescriptionActiveNoAssistant =>
      'Ваша подписка Premium активна. Вам доступны выделенные серверы, выбор локации, работа без рекламы и поддержка нашей команды';

  @override
  String get nextConfigAction => 'СЛЕД.';

  @override
  String nextConfig(String action) {
    return '$action КОНФИГ';
  }

  @override
  String get configNavOr => 'ИЛИ';

  @override
  String get configNavGroup => 'ГРУППА';

  @override
  String get configNavPrevious => 'НАЗАД';

  @override
  String get configNavNextConfig => 'Следующий конфиг';

  @override
  String get configNavPreviousConfig => 'Предыдущий конфиг';

  @override
  String get configNavNextGroup => 'Следующая группа';

  @override
  String get configNavPreviousGroup => 'Предыдущая группа';

  @override
  String get assistantTitle => 'Ассистент Defyx';

  @override
  String get assistantGreeting =>
      'Опишите проблему одним сообщением: что случилось, что вы уже пробовали и какой способ подключения используете. Одно полное сообщение — самый быстрый путь к хорошему ответу.';

  @override
  String get assistantInputHint => 'Весь вопрос одним сообщением…';

  @override
  String get assistantSend => 'Отправить';

  @override
  String get assistantTyping => 'Печатает…';

  @override
  String get assistantHeld =>
      'Здесь нужен сотрудник нашей команды. Откройте тикет, и вам ответят здесь.';

  @override
  String get assistantForwarded =>
      'Мы передали ваше сообщение в поддержку. Ответ может занять некоторое время. Загляните сюда позже.';

  @override
  String get assistantBusy =>
      'Сейчас я занят. Попробуйте через минуту или откройте тикет.';

  @override
  String get assistantFailed =>
      'Сейчас не получилось ответить. Попробуйте позже или откройте тикет.';

  @override
  String get assistantSolved => 'Решено';

  @override
  String get assistantNotSolved => 'Не решено, открыть тикет';

  @override
  String get assistantOpenTicket => 'Открыть тикет';

  @override
  String get assistantThanks => 'Рады, что помогло!';

  @override
  String assistantTicketOpened(int id, String title) {
    return 'Тикет #$id открыт: $title';
  }

  @override
  String assistantTicketClosed(int id) {
    return 'Тикет #$id закрыт.';
  }

  @override
  String get assistantTicketBanner =>
      'Вашим тикетом занимается служба поддержки. Новые сообщения уходят к ним, а их ответы появятся здесь.';

  @override
  String get assistantSupportTeam => 'Служба поддержки';

  @override
  String get assistantPreparing => 'Подготавливаем чат…';

  @override
  String get assistantStartFailed =>
      'Не удалось открыть чат. Проверьте подключение и попробуйте снова.';

  @override
  String get assistantRetry => 'Попробовать снова';

  @override
  String get assistantOff =>
      'Чат сейчас недоступен. Вы можете написать нам через форму тикета.';

  @override
  String get assistantOpenForm => 'Открыть форму тикета';

  @override
  String get assistantSendFailed =>
      'Сообщение не отправлено. Попробуйте снова.';

  @override
  String get assistantTooMany =>
      'За этот час вы задали много вопросов. Подождите немного или откройте тикет.';

  @override
  String get assistantName => 'DEFYX';

  @override
  String get assistantHint => 'Нужна помощь?';

  @override
  String get assistantAiNotice =>
      'Мы не несём ответственности за ответы ИИ; служба поддержки может прочитать ваш чат. Не отправляйте пароли и ссылки на конфиги. Мы удаляем личные данные, обезличиваем чаты для обучения и удаляем их через 90 дней.';

  @override
  String get assistantGetPremium => 'Оформить премиум';

  @override
  String get assistantNotSolvedPremium => 'Не решено, оформить премиум';

  @override
  String get assistantHeldFree =>
      'Здесь нужен сотрудник нашей команды. С премиумом вы можете открыть тикет, и вам ответят здесь.';

  @override
  String get assistantBusyFree =>
      'Сейчас много вопросов. Попробуйте через минуту. На вопросы пользователей премиума отвечаем в первую очередь.';

  @override
  String get assistantFailedFree =>
      'Сейчас не получилось ответить. Попробуйте позже.';

  @override
  String get assistantTooManyFree =>
      'За этот час вы задали много вопросов. Подождите немного.';

  @override
  String get assistantOffFree =>
      'Чат сейчас недоступен. Попробуйте позже. С премиумом вы можете написать нам через форму тикета.';

  @override
  String get assistantTicketPremium =>
      'Тикеты доступны только премиум-пользователям.';

  @override
  String get navVpn => 'VPN';

  @override
  String get stories => 'Истории';

  @override
  String get storyReadMore => 'Подробнее';

  @override
  String get storyHoldToPause => 'Удерживай, чтобы остановить';

  @override
  String get storyLike => 'Нравится';

  @override
  String get storyMute => 'Не показывать похожие истории';

  @override
  String get storyMuteQuestion => 'Больше не показывать похожие истории?';

  @override
  String get storyMuteYes => 'Да!';

  @override
  String get storyMuteCancel => 'Отмена';

  @override
  String storyMuteTopicQuestion(String topic) {
    return 'Больше не показывать истории из темы «$topic»?';
  }

  @override
  String get setupWizardTitle => 'Начало работы';

  @override
  String get setupWizardIntro =>
      'Вы впервые открыли Defyx: эти шаги по порядку подготовят всё к работе.';

  @override
  String setupWizardStepLabel(int number) {
    return 'ШАГ $number';
  }

  @override
  String get setupWizardStepProfile => 'Создание профиля';

  @override
  String get setupWizardStepFlowline => 'Загрузка Flowline';

  @override
  String get setupWizardStepConfiguration => 'Настройка';

  @override
  String get notificationOpenLink => 'Открыть';

  @override
  String get insightsTitle => 'Статистика';

  @override
  String get insightsHeadlineIs => '';

  @override
  String get insightsHeadlineTrust => 'заслуживает доверия';

  @override
  String get insightsCheckConnected => 'Подключено к VPN';

  @override
  String get insightsCheckLocation => 'Местоположение скрыто';

  @override
  String get insightsCheckSameCountry => 'Та же страна, что у вас';

  @override
  String get insightsCheckDnsActive => 'DNS работает';

  @override
  String get insightsCheckNoDnsLeaks => 'Нет утечек DNS';

  @override
  String get insightsCheckIpHidden => 'IP скрыт';

  @override
  String get insightsCheckPassed => 'пройдено';

  @override
  String get insightsCheckFailed => 'не защищено';

  @override
  String get insightsCheckUnknown => 'ещё не проверено';

  @override
  String get insightsCheckMeasuring => 'проверяется';

  @override
  String insightsActivityDays(int days) {
    return 'Активность за $days дней';
  }

  @override
  String get insightsDataUse => 'Расход трафика';

  @override
  String get insightsDataUseApps => 'Ваши приложения';

  @override
  String get insightsDataUseOwn => 'Сам Defyx';

  @override
  String insightsDataUseAtLeast(String amount) {
    return 'не меньше $amount';
  }

  @override
  String insightsDataUseInfo(int days) {
    return 'Сколько ваши приложения получили и отправили через Defyx за последние $days дней. Сам Defyx тоже расходует трафик, чтобы найти соединение и удержать его. Посчитать всё он не может, поэтому пишет «не меньше».';
  }

  @override
  String get insightsLiveData => 'Трафик сейчас';

  @override
  String insightsLiveDataInfo(int seconds) {
    return 'Сколько ваши приложения отправили и получили через Defyx за последние $seconds секунд. Пока вы подключены, обновляется каждые несколько секунд.';
  }

  @override
  String get insightsWeeklyUsage => 'Трафик за неделю';

  @override
  String insightsWeeklyUsageInfo(int days) {
    return 'Сколько ваши приложения отправили и получили через Defyx в каждый из последних $days дней. Нажмите на день, чтобы увидеть сумму.';
  }

  @override
  String get insightsPremiumOnly => 'Только Премиум';

  @override
  String get insightsTopProtocols => 'Топ протоколов';

  @override
  String get insightsTopLocations => 'Топ локаций';

  @override
  String get insightsOther => 'Другие';

  @override
  String insightsDuration(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String insightsMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get insightsNoActivity =>
      'Пока нет активности. Подключитесь, и она появится здесь.';

  @override
  String get insightsPrivacyNote =>
      'Хранится только на этом устройстве 14 дней и никуда не отправляется.';

  @override
  String get insightsClearHistory => 'Очистить историю';

  @override
  String get insightsClearConfirm =>
      'Удалить историю Defyx на этом устройстве? Это нельзя отменить.';

  @override
  String get insightsClearYes => 'Удалить';

  @override
  String get insightsSecure => 'Соединение защищено';

  @override
  String get insightsNotSecure => 'Соединение не защищено';

  @override
  String get insightsTapToConnect => 'Нажмите на замок, чтобы подключиться';

  @override
  String get insightsShieldTitle => 'Ваш щит';

  @override
  String get insightsShieldInfo =>
      'Он зелёный, когда вы подключены и ни одна проверка не провалена, и жёлтый, когда вы не подключены или какая-то проверка провалена. Нажмите на проверку, чтобы узнать, что она значит.';

  @override
  String get insightsCheckInfoConnected =>
      'Ваш трафик идёт через зашифрованный туннель Defyx, поэтому ваша сеть не может его прочитать или изменить.';

  @override
  String get insightsCheckInfoDnsActive =>
      'Имена сайтов определяются через туннель, а не вашим провайдером, поэтому он не видит, какие сайты вы открываете.';

  @override
  String get insightsCheckInfoNoDnsLeaks =>
      'Проверяет, что ни один запрос адреса сайта не уходит мимо туннеля к вашему провайдеру. Пока вы подключены, Defyx проверяет это собственным сервисом; до завершения проверки отметки нет.';

  @override
  String get insightsCheckInfoLocation =>
      'Сайты видят другую страну, а не ту, где вы находитесь.';

  @override
  String get insightsCheckInfoSameCountry =>
      'VPN-сервер находится в вашей стране. Сайты видят его адрес, а не ваш, но страна остаётся той же. Сервер в другой стране скроет и её.';

  @override
  String get insightsCheckInfoIpHidden => 'Сайты видят адрес VPN, а не ваш.';

  @override
  String insightsCheckNow(String state) {
    return 'Сейчас: $state';
  }

  @override
  String insightsActivityInfo(int days) {
    return 'Сколько Defyx защищал вас в каждый из последних $days дней. Нажмите на столбец, чтобы увидеть этот день.';
  }

  @override
  String get insightsTopProtocolsInfo =>
      'Способы подключения, которые защищали вас дольше всего. Defyx сам выбирает лучший для вашей сети.';

  @override
  String get insightsTopLocationsInfo =>
      'Страны, из которых выходил ваш трафик, — по убыванию времени.';

  @override
  String insightsAboutPart(String part) {
    return 'О разделе «$part»';
  }

  @override
  String get insightsPremiumFreeNow => 'Функция Premium, пока бесплатно';

  @override
  String get premiumFeatureInsights => 'СТАТИСТИКА ПОДКЛЮЧЕНИЯ';

  @override
  String get premiumFeatureFreeNow => 'ПОКА БЕСПЛАТНО';

  @override
  String get assistantPremiumOnly =>
      'Ассистент Defyx входит в премиум: быстрые ответы от нашего ИИ и тикет в поддержку, когда нужен человек.';

  @override
  String get assistantShareDetails => 'Передавать данные аккаунта и устройства';

  @override
  String get assistantShareDetailsNote =>
      'Когда вы пишете ассистенту, он видит ваш баланс, заказы, платежи, тикеты и данные устройства.';

  @override
  String get assistantHelpImprove => 'Помогать улучшать ИИ';

  @override
  String get assistantHelpImproveNote =>
      'Обезличенные чаты помогают нам улучшать ассистента.';

  @override
  String get settingsAssistantSection => 'Ассистент';

  @override
  String get assistantAiShortNotice => 'Ответы ИИ могут быть ошибочными!';

  @override
  String get assistantMoreDetails => 'Подробнее';

  @override
  String get assistantTicketTitle => 'Открыть тикет?';

  @override
  String get assistantTicketBody =>
      'Служба поддержки прочитает этот чат и ответит вам здесь.';

  @override
  String get assistantTicketSettings =>
      'Вместе с ним отправятся настройки приложения, чтобы мы помогли быстрее. Выбранные приложения и сайты не называются, только их число.';

  @override
  String get assistantAttachLogs =>
      'Приложить логи приложения (IP, серверы и ключи удаляются)';

  @override
  String get assistantTicketConfirm => 'Открыть';

  @override
  String get premiumFeatureAiAssistant => 'ПРИОРИТЕТНЫЙ ИИ-АССИСТЕНТ';

  @override
  String get premiumFeatureSupportTickets => 'ТИКЕТЫ В ПОДДЕРЖКУ';

  @override
  String get assistantTeaserExample => 'Пример';

  @override
  String get assistantTeaserQuestion =>
      'VPN подключается, но сайты не открываются.';

  @override
  String get assistantTeaserAnswer =>
      'Попробуйте другой способ подключения в настройках и подключитесь снова. Если не поможет, наша команда разберётся.';

  @override
  String get insightsTitleConnectedPassed => 'Вы подключены к VPN';

  @override
  String get insightsTitleConnectedFailed => 'Вы не подключены к VPN';

  @override
  String get insightsTitleDnsActivePassed => 'DNS включён';

  @override
  String get insightsTitleDnsActiveFailed => 'DNS выключен';

  @override
  String get insightsTitleNoDnsLeaksPassed => 'Утечек DNS нет';

  @override
  String get insightsTitleNoDnsLeaksFailed => 'Есть утечка DNS';

  @override
  String get insightsTitleLocationPassed => 'Ваше местоположение скрыто';

  @override
  String get insightsTitleLocationFailed => 'Ваше местоположение видно';

  @override
  String get insightsTitleIpHiddenPassed => 'Ваш IP скрыт';

  @override
  String get insightsTitleIpHiddenFailed => 'Ваш IP виден';

  @override
  String get confirm => 'Подтвердить';

  @override
  String assistantInLine(int position, num minutes) {
    final intl.NumberFormat minutesNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String minutesString = minutesNumberFormat.format(minutes);

    return 'Сейчас много вопросов. Вы $position-й в очереди, осталось примерно $minutesString мин. Можно закрыть чат: ответ будет здесь.';
  }

  @override
  String get assistantInLineFree =>
      'На вопросы пользователей премиума отвечаем в первую очередь.';

  @override
  String get networkStatusCut =>
      'Сейчас отключён зарубежный интернет. Дело не в вашем устройстве.';

  @override
  String get networkStatusOffline =>
      'Нет интернета. Проверьте Wi-Fi или мобильные данные.';

  @override
  String failedTryDeepScan(String deepScan) {
    return 'Слабый интернет? Включите «$deepScan» в настройках.';
  }

  @override
  String failedBuiltInOff(String reset) {
    return 'Встроенные методы выключены. Нажмите «$reset» в настройках, чтобы включить их.';
  }

  @override
  String get configFeedbackQuestion => 'Как вам качество соединения?';

  @override
  String get configFeedbackLike => 'Нравится';

  @override
  String get configFeedbackDislike => 'Не нравится';

  @override
  String get settingsQualityChecks => 'Автоматическая проверка';

  @override
  String get settingsQualityChecksNote =>
      'Расходует немного трафика, чтобы раньше заметить, что подключение стало медленным или перестало работать, и предложить следующий конфиг. Не больше нескольких МБ в день. На мобильных данных приостанавливается сама.';

  @override
  String get settingsConfigFeedback => 'Отзыв о подключении';

  @override
  String get settingsConfigFeedbackNote =>
      'Вскоре после подключения спрашивает, как вам качество соединения.';

  @override
  String get slowConnectionOffer =>
      'Подключение медленное. Попробуйте следующий конфиг: он может быть быстрее.';

  @override
  String get failingConnectionOffer =>
      'Подключение есть, но приложения не получают ответов. Попробуйте следующий конфиг.';

  @override
  String get deadConnectionOffer =>
      'Подключение перестало работать. Попробуйте следующий конфиг.';

  @override
  String get slowConnectionAgain =>
      'Подключение медленное. Попробуйте подключиться заново.';

  @override
  String get failingConnectionAgain =>
      'Подключение есть, но приложения не получают ответов. Попробуйте подключиться заново.';

  @override
  String get deadConnectionAgain =>
      'Подключение перестало работать. Подключитесь заново.';

  @override
  String get slowConnectionNext => 'Следующий конфиг';

  @override
  String get connectAgain => 'Подключиться заново';

  @override
  String get slowConnectionNotNow => 'Не сейчас';

  @override
  String vpnNoticeConnected(String method) {
    return 'Подключено через $method';
  }

  @override
  String get vpnNoticeFailed => 'Не удалось подключиться';

  @override
  String get vpnNoticeNothingConnected =>
      'Ни один конфиг не подключился. Откройте Defyx, чтобы попробовать снова.';

  @override
  String get vpnNoticeAlerts => 'Проблемы с подключением';

  @override
  String get supportFormGreeting =>
      'Напишите всё одним сообщением, нажмите «Отправить» и дождитесь ответа. Писать ещё раз не нужно.';

  @override
  String get supportFormSteps => 'Как это работает';

  @override
  String get supportFormStepWrite => 'Опишите всё';

  @override
  String get supportFormStepSend => 'Нажмите «Отправить»';

  @override
  String get supportFormStepWait => 'Дождитесь ответа';

  @override
  String get supportFormStepWaitSupport => 'Дождитесь ответа поддержки';

  @override
  String get supportFormTopic => 'С чем связан вопрос?';

  @override
  String get supportFormSkip => 'Пропустить';

  @override
  String get supportFormHints => 'Что поможет:';

  @override
  String get supportFormHintWhat => 'Что случилось и с какого времени?';

  @override
  String get supportFormHintError => 'Точный текст ошибки, если она есть';

  @override
  String get supportFormHintTried => 'Что вы уже пробовали?';

  @override
  String get supportFormMessage => 'Опишите всё здесь…';

  @override
  String get supportFormNotSent =>
      'Ещё не отправлено. Добавьте всё, что забыли, затем нажмите «Отправить».';

  @override
  String get supportFormTooShort =>
      'Напишите чуть подробнее: что случилось и с какого времени?';

  @override
  String get supportFormQuestionSent =>
      '✅ Вопрос отправлен. Ответ придёт сюда, писать ещё раз не нужно.';

  @override
  String get supportFormFollowUp =>
      'Чего-то не хватает? Напишите одним сообщением и нажмите «Отправить».';

  @override
  String get supportFormNewQuestion => 'Новый вопрос';

  @override
  String get supportFormForgot => 'Забыл(а) кое-что';

  @override
  String get supportFormForgotPrompt =>
      'Что вы забыли? Напишите одним сообщением и нажмите «Отправить». Это можно сделать один раз.';

  @override
  String supportFormWaiting(int id) {
    return 'Тикет #$id у поддержки. Пожалуйста, дождитесь ответа. Он придёт сюда, писать ещё раз не нужно.';
  }

  @override
  String supportFormAnswered(int id) {
    return 'Поддержка ответила на тикет #$id.';
  }

  @override
  String get supportFormReplyPrompt =>
      'Ещё нужна помощь? Напишите всё одним сообщением, затем нажмите «Отправить» и дождитесь ответа поддержки.';

  @override
  String get supportFormHeldBack =>
      'Это не отправлено. Ваш тикет у поддержки, пожалуйста, дождитесь ответа.';

  @override
  String get supportFormClosed =>
      'Тот тикет закрыт. Если помощь ещё нужна, задайте новый вопрос.';

  @override
  String get supportFormTicketBody =>
      'Ваш вопрос уйдёт в поддержку так, как вы его написали. Затем дождитесь ответа здесь: писать ещё раз не нужно.';

  @override
  String get supportFormTicketSend => 'Отправить тикет';

  @override
  String get crashLogs => 'Логи сбоев';

  @override
  String get crashLogsNote =>
      'Сбои прошлых запусков. Хранятся только на этом устройстве; скопируйте их, чтобы отправить в поддержку.';

  @override
  String get crashLogsEmpty => 'На этом устройстве сбоев не записано.';

  @override
  String get crashLogsCopied => 'Логи сбоев скопированы в буфер обмена';

  @override
  String get crashLogCore => 'Сбой ядра';

  @override
  String get crashLogTunnel => 'Сбой туннеля';

  @override
  String get crashLogRecovered => 'Ошибка ядра, приложение не закрылось';

  @override
  String get spokenDisconnecting => 'Отключение';

  @override
  String get spokenCoreDown => 'VPN не работает';

  @override
  String get spokenStopConnecting => 'Остановить подключение';

  @override
  String spokenConfigStep(int step, int total) {
    return 'Конфиг $step из $total';
  }

  @override
  String spokenConfigStepOnly(int step) {
    return 'Конфиг $step';
  }

  @override
  String spokenConnectedFor(int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours часа ',
      many: '$hours часов ',
      few: '$hours часа ',
      one: '$hours час ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes минуты',
      many: '$minutes минут',
      few: '$minutes минуты',
      one: '$minutes минуту',
    );
    return 'Подключено уже $_temp0$_temp1';
  }

  @override
  String spokenLocation(String country) {
    return 'Местоположение: $country';
  }

  @override
  String spokenPing(String ms) {
    return 'Пинг в миллисекундах: $ms';
  }

  @override
  String get spokenPingMeasuring => 'Измеряем пинг';

  @override
  String get spokenPingAgain => 'Измерить ещё раз';

  @override
  String get spokenStartSpeedTest => 'Начать тест скорости';

  @override
  String get spokenStopSpeedTest => 'Останавливает тест скорости';

  @override
  String get spokenRefresh => 'Обновить';

  @override
  String get spokenAdd => 'Добавить';

  @override
  String spokenRemove(String name) {
    return 'Удалить $name';
  }

  @override
  String get spokenShowPassword => 'Показать пароль';

  @override
  String get spokenHidePassword => 'Скрыть пароль';

  @override
  String get spokenNextStory => 'Следующая история';

  @override
  String get spokenPreviousStory => 'Предыдущая история';

  @override
  String get spokenAd => 'Реклама';

  @override
  String get spokenCopies => 'Скопировать';

  @override
  String get spokenCopied => 'Скопировано';
}
